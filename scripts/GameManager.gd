extends Node

# Persistent game state across scenes and days
var total_money: int = 0
var current_day: int = 1
var sound_muted: bool = false
var master_volume: float = 1.0

# Signals for UI updates
signal money_changed(new_amount: int)
signal day_changed(new_day: int)
signal sound_toggled(muted: bool)

func _ready() -> void:
	_setup_custom_cursors()

func _setup_custom_cursors() -> void:
	var arrow_tex: Texture2D = load("res://assets/images/ui/cursor_pointer.png")
	var pointing_tex: Texture2D = load("res://assets/images/ui/cursor_pointing.png")
	
	# Hotspot at (6, 2): exact fingertip of the glove
	var tip_hotspot = Vector2(6, 2)
	
	if arrow_tex:
		Input.set_custom_mouse_cursor(arrow_tex, Input.CURSOR_ARROW, tip_hotspot)
	if pointing_tex:
		Input.set_custom_mouse_cursor(pointing_tex, Input.CURSOR_POINTING_HAND, tip_hotspot)

func add_money(amount: int) -> void:
	total_money += amount
	money_changed.emit(total_money)

func next_day() -> void:
	current_day += 1
	day_changed.emit(current_day)

func toggle_sound() -> bool:
	sound_muted = !sound_muted
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), sound_muted)
	sound_toggled.emit(sound_muted)
	return sound_muted

func set_volume(val: float) -> void:
	master_volume = clamp(val, 0.0, 1.0)
	var bus_idx = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(master_volume))
