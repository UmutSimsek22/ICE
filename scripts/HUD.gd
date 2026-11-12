extends Control

signal next_day_requested()
signal sound_toggled()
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

func _ready() -> void:
	modal_day_end.visible = false
	btn_sound.pressed.connect(_on_sound_pressed)
	btn_next_day.pressed.connect(_on_next_day_pressed)
	$ModalDayEnd/VBox/BtnMainMenu.pressed.connect(_on_menu_pressed)
	
	GameManager.money_changed.connect(update_money)
	GameManager.day_changed.connect(update_day)
	update_money(GameManager.total_money)
	update_day(GameManager.current_day)

func update_money(amount: int) -> void:
	lbl_money.text = "$" + str(amount)

func update_day(day: int) -> void:
	lbl_day.text = "GÜN " + str(day)

func update_customer_count(current_idx: int, total_today: int = 3) -> void:
	lbl_customer.text = "Müşteri: " + str(current_idx) + "/" + str(total_today)

func _on_sound_pressed() -> void:
	var muted = GameManager.toggle_sound()
	btn_sound.modulate = Color(0.6, 0.6, 0.6, 1) if muted else Color(1, 1, 1, 1)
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
	return_to_menu_requested.emit()
