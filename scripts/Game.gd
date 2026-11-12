extends Node2D

@onready var customer: Area2D = $Customer
@onready var stand: Area2D = $IceCreamStand
@onready var hud: Control = $CanvasLayer/HUD
@onready var cursor_scoop: Sprite2D = $CursorScoop

# Tub click areas
@onready var tub_chocolate: Area2D = $Tubs/TubChocolate
@onready var tub_vanilla: Area2D = $Tubs/TubVanilla
@onready var tub_strawberry: Area2D = $Tubs/TubStrawberry
@onready var trash_can: Area2D = $TrashCan

# Day stats
var customers_today: int = 0
const MAX_CUSTOMERS_PER_DAY: int = 3
var day_sold_scoops: int = 0
var day_earned_money: int = 0

var current_scoop_flavor: String = "" # Flavor held on scoop cursor

const FLAVORS = ["chocolate", "vanilla", "strawberry"]

func _ready() -> void:
	# Hide default mouse cursor, use interactive ice cream scoop cursor
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
	tub_chocolate.input_event.connect(func(_vp, ev, _shape): _on_tub_clicked("chocolate", ev))
	tub_vanilla.input_event.connect(func(_vp, ev, _shape): _on_tub_clicked("vanilla", ev))
	tub_strawberry.input_event.connect(func(_vp, ev, _shape): _on_tub_clicked("strawberry", ev))
	
	stand.input_event.connect(_on_stand_clicked)
	stand.cone_delivered.connect(_on_cone_delivered)
	customer.customer_served.connect(_on_customer_served)
	
	hud.next_day_requested.connect(_on_next_day_requested)
	hud.return_to_menu_requested.connect(_on_return_to_menu)
	
	_start_new_day()

func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _process(_delta: float) -> void:
	cursor_scoop.global_position = get_global_mouse_position()

func _start_new_day() -> void:
	customers_today = 0
	day_sold_scoops = 0
	day_earned_money = 0
	stand.clear_cone()
	_clear_cursor_scoop()
	hud.update_day(GameManager.current_day)
	_next_customer()

func _next_customer() -> void:
	if customers_today >= MAX_CUSTOMERS_PER_DAY:
		_end_day()
		return
	
	customers_today += 1
	hud.update_customer_count(customers_today, MAX_CUSTOMERS_PER_DAY)
	
	# Generate random order (1 to 3 scoops)
	var num_scoops = randi_range(1, 3)
	var order: Array[String] = []
	for i in range(num_scoops):
		order.append(FLAVORS[randi() % FLAVORS.size()])
	
	# Delay 1.5 seconds then customer arrives with ding-dong bell
	await get_tree().create_timer(1.2).timeout
	customer.arrive(order)

func _on_tub_clicked(flavor: String, event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		current_scoop_flavor = flavor
		SoundManager.play_sound("scoop")
		_update_cursor_scoop_visual()

func _update_cursor_scoop_visual() -> void:
	if current_scoop_flavor != "":
		# Show scoop loaded with flavor
		cursor_scoop.modulate = Color(1, 1, 1, 1)
		# Little rotation tilt bounce
		var tween = create_tween()
		tween.tween_property(cursor_scoop, "rotation_degrees", -15.0, 0.1)
		tween.tween_property(cursor_scoop, "rotation_degrees", 0.0, 0.1)

func _clear_cursor_scoop() -> void:
	current_scoop_flavor = ""

func _on_stand_clicked(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if current_scoop_flavor != "":
			if stand.can_add_scoop():
				stand.add_scoop(current_scoop_flavor)
				_clear_cursor_scoop()

func _on_cone_delivered(scoops: Array[String], target_area: Area2D) -> void:
	if target_area == customer:
		var is_correct = customer.check_order(scoops)
		if is_correct:
			# Correct! $1 per scoop
			var earned = scoops.size()
			day_sold_scoops += scoops.size()
			day_earned_money += earned
			GameManager.add_money(earned)
			SoundManager.play_sound("cash")
			stand.clear_cone()
		else:
			# Wrong order: customer rejects, player keeps cone and can throw to trash or reset
			pass

func _on_customer_served(success: bool) -> void:
	if success:
		_next_customer()

func _end_day() -> void:
	hud.show_day_end_summary(day_sold_scoops, day_earned_money, GameManager.total_money)

func _on_next_day_requested() -> void:
	GameManager.next_day()
	_start_new_day()

func _on_return_to_menu() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
