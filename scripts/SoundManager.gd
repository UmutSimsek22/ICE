extends Node

# Sound synthesis and playback helper
var audio_players: Dictionary = {}

const BELL_PATH = "res://assets/audio/bell.wav"
const SCOOP_PATH = "res://assets/audio/scoop.wav"
const CASH_PATH = "res://assets/audio/cash.wav"
const TRASH_PATH = "res://assets/audio/trash.wav"
const CLICK_PATH = "res://assets/audio/click.wav"
const ERROR_PATH = "res://assets/audio/error.wav"
const BGM_PATH = "res://assets/audio/bgm.wav"

var bgm_player: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bgm_player = AudioStreamPlayer.new()
	bgm_player.stream = load(BGM_PATH)
	bgm_player.volume_db = -6.0
	add_child(bgm_player)
	bgm_player.finished.connect(_on_bgm_finished)
	bgm_player.play()

func _on_bgm_finished() -> void:
	bgm_player.play()

func play_sound(sound_name: String) -> void:
	if GameManager.sound_muted:
		return
	var stream: AudioStream = null
	match sound_name:
		"bell": stream = load(BELL_PATH)
		"scoop": stream = load(SCOOP_PATH)
		"cash": stream = load(CASH_PATH)
		"trash": stream = load(TRASH_PATH)
		"click": stream = load(CLICK_PATH)
		"error": stream = load(ERROR_PATH)
	
	if stream:
		var p = AudioStreamPlayer.new()
		p.stream = stream
		add_child(p)
		p.finished.connect(func(): p.queue_free())
		p.play()
