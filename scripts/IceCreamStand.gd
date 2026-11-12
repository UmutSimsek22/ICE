extends Area2D

# Stand holding the cone and stacked ice cream scoops
# Supports drag & drop delivery to customer or trash bin

signal cone_delivered(scoops: Array[String], target_area: Area2D)
signal scoop_added(flavor: String)

@onready var cone_sprite: Sprite2D = $ConeSprite
@onready var scoops_node: Node2D = $Scoops

var scoops: Array[String] = [] # e.g. ["chocolate", "vanilla"]
var is_dragging: bool = false
var initial_position: Vector2
var drag_offset: Vector2 = Vector2.ZERO

const MAX_SCOOPS: int = 3

func _ready() -> void:
	initial_position = global_position
	input_event.connect(_on_input_event)

func can_add_scoop() -> bool:
	return scoops.size() < MAX_SCOOPS

func add_scoop(flavor: String) -> bool:
	if not can_add_scoop():
		return false
	
	scoops.append(flavor)
	var scoop_spr = Sprite2D.new()
	var texture_path = "res://assets/images/gameplay/scoop_" + flavor + "_clean.png"
	scoop_spr.texture = load(texture_path)
	scoop_spr.scale = Vector2(0.85, 0.85)
	
	# Position each scoop stacked on the cone
	# Cone top is at approx y = -45
	var stack_idx = scoops.size() - 1
	var y_offset = -55 - (stack_idx * 40)
	scoop_spr.position = Vector2(0, y_offset)
	scoops_node.add_child(scoop_spr)
	
	# Little squish bounce animation
	scoop_spr.scale = Vector2(1.1, 0.6)
	var tween = create_tween()
	tween.tween_property(scoop_spr, "scale", Vector2(0.85, 0.85), 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
	SoundManager.play_sound("scoop")
	scoop_added.emit(flavor)
	return true

func clear_cone() -> void:
	scoops.clear()
	for child in scoops_node.get_children():
		child.queue_free()
	global_position = initial_position
	is_dragging = false
	visible = true

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if scoops.size() > 0:
				is_dragging = true
				drag_offset = global_position - get_global_mouse_position()
		else:
			if is_dragging:
				_finish_drag()

func _input(event: InputEvent) -> void:
	if is_dragging and event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_finish_drag()

func _process(_delta: float) -> void:
	if is_dragging:
		global_position = get_global_mouse_position() + drag_offset

func _finish_drag() -> void:
	is_dragging = false
	# Check overlapping areas for Customer or Trash
	var overlapping = get_overlapping_areas()
	var delivered = false
	
	for area in overlapping:
		if area.name == "Customer" or area.is_in_group("customer"):
			cone_delivered.emit(scoops.duplicate(), area)
			delivered = true
			break
		elif area.name == "TrashCan" or area.is_in_group("trash"):
			SoundManager.play_sound("trash")
			clear_cone()
			delivered = true
			break
	
	if not delivered:
		# Return back to stand smoothly
		var tween = create_tween()
		tween.tween_property(self, "global_position", initial_position, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
