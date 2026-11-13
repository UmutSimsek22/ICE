extends Control

signal next_day_requested()
signal return_to_menu_requested()

@onready var lbl_day: Label = $TopLeft/DayPill/VBox/LblDay
@onready var lbl_customer: Label = $TopLeft/DayPill/VBox/LblCustomer
@onready var lbl_money: Label = $TopRight/MoneyBoard/LblMoney
@onready var btn_sound: TextureButton = $TopRight/BtnSound
@onready var modal_day_end: PanelContainer = $ModalDayEnd
@onready var lbl_end_sold: Label = $ModalDayEnd/VBox/Stats/LblSold
@onready var lbl_end_earned: Label = $ModalDayEnd/VBox/Stats/LblEarned
@onready var lbl_end_total: Label = $ModalDayEnd/VBox/Stats/LblTotal
@onready var btn_next_day: Button = $ModalDayEnd/VBox/BtnNextDay

@onready var pause_overlay: ColorRect = $PauseOverlay
@onready var btn_resume: Button = $PauseOverlay/PauseModal/VBox/BtnResume
@onready var btn_pause_menu: Button = $PauseOverlay/PauseModal/VBox/BtnPauseMenu
@onready var btn_pause_quit: Button = $PauseOverlay/PauseModal/VBox/BtnPauseQuit

const TEX_SOUND_ON = preload("res://assets/images/ui/btn_sound.png")
const TEX_SOUND_MUTED = preload("res://assets/images/ui/btn_sound_muted.png")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	modal_day_end.visible = false
	pause_overlay.visible = false
	
	btn_sound.pressed.connect(_on_sound_pressed)
	btn_next_day.pressed.connect(_on_next_day_pressed)
	$ModalDayEnd/VBox/BtnMainMenu.pressed.connect(_on_menu_pressed)
	
	btn_resume.pressed.connect(_on_resume_pressed)
	btn_pause_menu.pressed.connect(_on_pause_menu_pressed)
	btn_pause_quit.pressed.connect(_on_pause_quit_pressed)
	
	GameManager.money_changed.connect(update_money)
	GameManager.day_changed.connect(update_day)
	update_money(GameManager.total_money)
	update_day(GameManager.current_day)
	_refresh_sound_icon()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if modal_day_end.visible:
			return
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	var new_paused = not get_tree().paused
	get_tree().paused = new_paused
	pause_overlay.visible = new_paused
	SoundManager.play_sound("click")

func _on_resume_pressed() -> void:
	SoundManager.play_sound("click")
	get_tree().paused = false
	pause_overlay.visible = false

func _on_pause_menu_pressed() -> void:
	SoundManager.play_sound("click")
	get_tree().paused = false
	pause_overlay.visible = false
	return_to_menu_requested.emit()

func _on_pause_quit_pressed() -> void:
	SoundManager.play_sound("click")
	get_tree().quit()

func update_money(amount: int) -> void:
	lbl_money.text = "$" + str(amount)

func update_day(day: int) -> void:
	lbl_day.text = "GÜN " + str(day)

func update_customer_count(current_idx: int, total_today: int = 3) -> void:
	lbl_customer.text = "Müşteri: " + str(current_idx) + "/" + str(total_today)

func _refresh_sound_icon() -> void:
	btn_sound.texture_normal = TEX_SOUND_MUTED if GameManager.sound_muted else TEX_SOUND_ON

func _on_sound_pressed() -> void:
	GameManager.toggle_sound()
	_refresh_sound_icon()
	SoundManager.play_sound("click")

func show_day_end_summary(sold_scoops: int, earned_today: int, total_balance: int) -> void:
	lbl_end_sold.text = "Bugün Satılan Top: " + str(sold_scoops) + " Adet"
	lbl_end_earned.text = "Bugünkü Kazanç: $" + str(earned_today)
	lbl_end_total.text = "Toplam Kasa: $" + str(total_balance)
	modal_day_end.visible = true
	SoundManager.play_sound("cash")

func _on_next_day_pressed() -> void:
	SoundManager.play_sound("click")
	modal_day_end.visible = false
	next_day_requested.emit()

func _on_menu_pressed() -> void:
	SoundManager.play_sound("click")
	get_tree().paused = false
	return_to_menu_requested.emit()
