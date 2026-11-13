extends Node2D

@onready var customer: Area2D = $Customer
@onready var stand: Area2D = $IceCreamStand
@onready var hud: Control = $CanvasLayer/HUD
@onready var held_scoop: Sprite2D = $HeldScoop
@onready var scoop_tray: Area2D = $ScoopTray
@onready var scoop_on_tray: Sprite2D = $ScoopTray/ScoopOnTray

# Tub click areas
@onready var tub_chocolate: Area2D = $Tubs/TubChocolate
@onready var tub_vanilla: Area2D = $Tubs/TubVanilla
@onready var tub_strawberry: Area2D = $Tubs/TubStrawberry
@onready var trash_can: Area2D = $TrashCan

const TEX_SCOOP_EMPTY = preload("res://assets/images/gameplay/scoop_empty.png")
const SCOOP_TEXTURES = {
	"vanilla": preload("res://assets/images/gameplay/scoop_vanilla.png"),
	"strawberry": preload("res://assets/images/gameplay/scoop_strawberry.png"),
	"chocolate": preload("res://assets/images/gameplay/scoop_chocolate.png"),
}

const FLAVORS: Array[String] = ["chocolate", "vanilla", "strawberry"]
const MAX_CUSTOMERS_PER_DAY: int = 3

# Day stats
var customers_today: int = 0
var day_sold_scoops: int = 0
var day_earned_money: int = 0
var day_customer_variants: Array[int] = [0, 1, 2]

# Scoop state
var is_holding_scoop: bool = false
var current_scoop_flavor: String = "" # "" when scoop is empty

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	tub_chocolate.input_event.connect(func(_vp, ev, _shape): _on_tub_clicked("chocolate", ev))
	tub_vanilla.input_event.connect(func(_vp, ev, _shape): _on_tub_clicked("vanilla", ev))
	tub_strawberry.input_event.connect(func(_vp, ev, _shape): _on_tub_clicked("strawberry", ev))
	scoop_tray.input_event.connect(_on_scoop_tray_clicked)
	
	stand.cone_clicked.connect(_on_stand_clicked)
	stand.cone_delivered.connect(_on_cone_delivered)
	customer.customer_served.connect(_on_customer_served)
	
	hud.next_day_requested.connect(_on_next_day_requested)
	hud.return_to_menu_requested.connect(_on_return_to_menu)
	
	_start_new_day()

func _process(_delta: float) -> void:
	if is_holding_scoop:
		held_scoop.global_position = get_global_mouse_position()

func _start_new_day() -> void:
	customers_today = 0
	day_sold_scoops = 0
	day_earned_money = 0
	day_customer_variants = [0, 1, 2]
	day_customer_variants.shuffle()
	
	stand.clear_cone()
	_reset_scoop_to_tray()
	hud.update_day(GameManager.current_day)
	hud.update_customer_count(1, MAX_CUSTOMERS_PER_DAY)
	_spawn_next_customer(1.0)

func _spawn_next_customer(wait_seconds: float) -> void:
	if customers_today >= MAX_CUSTOMERS_PER_DAY:
		_end_day()
		return
	
	await get_tree().create_timer(wait_seconds).timeout
	if not is_inside_tree():
		return
	
	var variant_idx = day_customer_variants[customers_today % day_customer_variants.size()]
	customers_today += 1
	hud.update_customer_count(customers_today, MAX_CUSTOMERS_PER_DAY)
	
	# Generate random order (1 to 3 scoops)
	var num_scoops = randi_range(1, 3)
	var order: Array[String] = []
	for i in range(num_scoops):
		order.append(FLAVORS[randi() % FLAVORS.size()])
	
	customer.arrive(order, variant_idx)

func _reset_scoop_to_tray() -> void:
	is_holding_scoop = false
	current_scoop_flavor = ""
	held_scoop.visible = false
	held_scoop.texture = TEX_SCOOP_EMPTY
	scoop_on_tray.visible = true
	stand.set_drag_enabled(true)

func _on_scoop_tray_clicked(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_holding_scoop:
			# Pick up scoop from tray
			is_holding_scoop = true
			current_scoop_flavor = ""
			held_scoop.texture = TEX_SCOOP_EMPTY
			held_scoop.global_position = get_global_mouse_position()
			held_scoop.visible = true
			scoop_on_tray.visible = false
			stand.set_drag_enabled(false)
			SoundManager.play_sound("click")
		else:
			if current_scoop_flavor == "":
				# Return empty scoop back to tray
				_reset_scoop_to_tray()
				SoundManager.play_sound("click")
			else:
				# Cannot put a loaded scoop back onto the tray
				SoundManager.play_sound("error")
				_shake_node(held_scoop)

func _on_tub_clicked(flavor: String, event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_holding_scoop:
			# Must pick up the scoop from the tray first
			SoundManager.play_sound("error")
			_pulse_node(scoop_on_tray)
			return
		
		if current_scoop_flavor == "":
			# Scoop this flavor
			current_scoop_flavor = flavor
			held_scoop.texture = SCOOP_TEXTURES[flavor]
			SoundManager.play_sound("scoop")
			_tilt_scoop()
		elif current_scoop_flavor == flavor:
			# Return held scoop back into its matching tub
			current_scoop_flavor = ""
			held_scoop.texture = TEX_SCOOP_EMPTY
			SoundManager.play_sound("scoop")
			_tilt_scoop()
		else:
			# Already holding another flavor: cannot switch directly
			SoundManager.play_sound("error")
			_shake_node(held_scoop)

func _on_stand_clicked() -> void:
	if is_holding_scoop and current_scoop_flavor != "":
		if stand.can_add_scoop():
			stand.add_scoop(current_scoop_flavor)
			current_scoop_flavor = ""
			held_scoop.texture = TEX_SCOOP_EMPTY
		else:
			SoundManager.play_sound("error")
			_shake_node(held_scoop)

func _on_cone_delivered(scoops: Array[String], target_area: Area2D) -> void:
	if target_area == customer:
		if not customer.is_active:
			SoundManager.play_sound("error")
			stand.return_to_stand()
			return
		var is_correct = customer.check_order(scoops)
		if is_correct:
			var earned = scoops.size()
			day_sold_scoops += scoops.size()
			day_earned_money += earned
			GameManager.add_money(earned)
			SoundManager.play_sound("cash")
			stand.clear_cone()
		else:
			stand.return_to_stand()

func _on_customer_served(success: bool) -> void:
	if success:
		if customers_today >= MAX_CUSTOMERS_PER_DAY:
			_end_day()
		else:
			_spawn_next_customer(2.0)

func _end_day() -> void:
	hud.show_day_end_summary(day_sold_scoops, day_earned_money, GameManager.total_money)

func _on_next_day_requested() -> void:
	GameManager.next_day()
	_start_new_day()

func _on_return_to_menu() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _tilt_scoop() -> void:
	var tween = create_tween()
	tween.tween_property(held_scoop, "rotation_degrees", -18.0, 0.08)
	tween.tween_property(held_scoop, "rotation_degrees", 0.0, 0.1)

func _shake_node(node: Node2D) -> void:
	var orig_rot = node.rotation_degrees
	var tween = create_tween()
	tween.tween_property(node, "rotation_degrees", orig_rot - 12.0, 0.05)
	tween.tween_property(node, "rotation_degrees", orig_rot + 12.0, 0.05)
	tween.tween_property(node, "rotation_degrees", orig_rot - 8.0, 0.04)
	tween.tween_property(node, "rotation_degrees", orig_rot, 0.04)

func _pulse_node(node: Node2D) -> void:
	var orig_scale = node.scale
	var tween = create_tween()
	tween.tween_property(node, "scale", orig_scale * 1.18, 0.12)
	tween.tween_property(node, "scale", orig_scale, 0.12)
