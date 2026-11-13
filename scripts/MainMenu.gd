extends Control

@onready var btn_basla: TextureButton = $ButtonsContainer/BtnBasla
@onready var btn_oynanis: TextureButton = $ButtonsContainer/BtnOynanis
@onready var btn_ayarlar: TextureButton = $ButtonsContainer/BtnAyarlar
@onready var btn_cikis: TextureButton = $ButtonsContainer/BtnCikis

@onready var modal_oynanis: PanelContainer = $Modals/ModalOynanis
@onready var modal_ayarlar: PanelContainer = $Modals/ModalAyarlar

@onready var slider_volume: HSlider = $Modals/ModalAyarlar/VBox/VolumeRow/HSlider
@onready var check_fullscreen: CheckBox = $Modals/ModalAyarlar/VBox/FullscreenRow/CheckBox

func _ready() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	btn_basla.pressed.connect(_on_basla_pressed)
	btn_oynanis.pressed.connect(_on_oynanis_pressed)
	btn_ayarlar.pressed.connect(_on_ayarlar_pressed)
	btn_cikis.pressed.connect(_on_cikis_pressed)
	
	$Modals/ModalOynanis/VBox/BtnCloseOynanis.pressed.connect(func(): 
		SoundManager.play_sound("click")
		modal_oynanis.hide()
	)
	$Modals/ModalAyarlar/VBox/BtnCloseAyarlar.pressed.connect(func(): 
		SoundManager.play_sound("click")
		modal_ayarlar.hide()
	)
	
	if slider_volume:
		slider_volume.value = GameManager.master_volume
		slider_volume.value_changed.connect(_on_volume_changed)
	
	if check_fullscreen:
		check_fullscreen.button_pressed = (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
		check_fullscreen.toggled.connect(_on_fullscreen_toggled)

func _on_basla_pressed() -> void:
	SoundManager.play_sound("click")
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_oynanis_pressed() -> void:
	SoundManager.play_sound("click")
	modal_oynanis.show()

func _on_ayarlar_pressed() -> void:
	SoundManager.play_sound("click")
	modal_ayarlar.show()

func _on_cikis_pressed() -> void:
	SoundManager.play_sound("click")
	get_tree().quit()

func _on_volume_changed(val: float) -> void:
	GameManager.set_volume(val)

func _on_fullscreen_toggled(button_pressed: bool) -> void:
	SoundManager.play_sound("click")
	if button_pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
