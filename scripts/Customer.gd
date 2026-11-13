extends Area2D

# Represents a customer with an order bubble
signal customer_served(success: bool)

@onready var sprite: Sprite2D = $Sprite2D
@onready var bubble: Control = $OrderBubble
@onready var icons_container: HBoxContainer = $OrderBubble/HBox

const CUSTOMER_TEXTURES: Array[String] = [
	"res://assets/images/gameplay/customer_1.png",
	"res://assets/images/gameplay/customer_2.png",
	"res://assets/images/gameplay/customer_3.png",
]
const SPRITE_SCALE: float = 0.76
const SILL_BOTTOM_Y: float = 175.0

var order: Array[String] = [] # e.g. ["strawberry", "chocolate"]
var is_active: bool = false

func _ready() -> void:
	visible = false

func arrive(new_order: Array[String], variant_idx: int = -1) -> void:
	order = new_order.duplicate()
	is_active = true
	visible = true
	
	var idx = variant_idx if (variant_idx >= 0 and variant_idx < CUSTOMER_TEXTURES.size()) else (randi() % CUSTOMER_TEXTURES.size())
	var tex: Texture2D = load(CUSTOMER_TEXTURES[idx])
	sprite.texture = tex
	sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	# Align bottom of customer's folded hands right onto the truck window sill
	sprite.position = Vector2(0.0, SILL_BOTTOM_Y - (tex.get_height() * SPRITE_SCALE * 0.5))
	
	_update_bubble_display()
	SoundManager.play_sound("bell")
	
	# Arrival bounce animation
	scale = Vector2(0.2, 0.2)
	modulate.a = 0.0
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 1.0, 0.3)

func _update_bubble_display() -> void:
	for child in icons_container.get_children():
		child.queue_free()
	
	var counts: Dictionary = {}
	for flavor in order:
		counts[flavor] = counts.get(flavor, 0) + 1
	
	for flavor in counts.keys():
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 6)
		
		var icon = TextureRect.new()
		var icon_path = "res://assets/images/ui/icon_scoop_" + flavor + "_clean.png"
		icon.texture = load(icon_path)
		icon.custom_minimum_size = Vector2(46, 42)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hbox.add_child(icon)
		
		var lbl = Label.new()
		lbl.text = "x" + str(counts[flavor])
		lbl.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2, 1))
		lbl.add_theme_font_size_override("font_size", 24)
		hbox.add_child(lbl)
		
		icons_container.add_child(hbox)

func check_order(delivered_scoops: Array[String]) -> bool:
	if not is_active:
		return false
	
	var sorted_order = order.duplicate()
	sorted_order.sort()
	var sorted_delivered = delivered_scoops.duplicate()
	sorted_delivered.sort()
	
	if sorted_order == sorted_delivered:
		_depart(true)
		return true
	else:
		SoundManager.play_sound("error")
		_shake_head()
		return false

func _shake_head() -> void:
	var orig_x = position.x
	var tween = create_tween()
	tween.tween_property(self, "position:x", orig_x - 15, 0.08)
	tween.tween_property(self, "position:x", orig_x + 15, 0.08)
	tween.tween_property(self, "position:x", orig_x - 10, 0.06)
	tween.tween_property(self, "position:x", orig_x + 10, 0.06)
	tween.tween_property(self, "position:x", orig_x, 0.06)

func _depart(success: bool) -> void:
	is_active = false
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2(0.1, 0.1), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	await tween.finished
	visible = false
	customer_served.emit(success)
