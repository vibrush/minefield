class_name AudioManager
extends Node

const SOUND_FILES := {
	&"reveal": "res://assets/audio/reveal.wav",
	&"flag": "res://assets/audio/flag.wav",
	&"explosion": "res://assets/audio/explosion.wav",
	&"damage": "res://assets/audio/damage.wav",
	&"protected": "res://assets/audio/protected.wav",
	&"respawn": "res://assets/audio/respawn.wav",
	&"victory": "res://assets/audio/victory.wav",
	&"denied": "res://assets/audio/denied.wav",
	&"click": "res://assets/audio/click.wav",
}

const BGM_FILES := {
	&"menu": "res://assets/audio/bgm_menu.wav",
	&"gameplay": "res://assets/audio/bgm_gameplay.wav",
	&"finish": "res://assets/audio/bgm_finish.wav",
}

var _players := {}
var _bgm_player: AudioStreamPlayer
var _bgm_streams := {}
var _current_bgm := &""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for sound_name in SOUND_FILES.keys():
		var path: String = SOUND_FILES[sound_name]
		if not ResourceLoader.exists(path):
			continue
		var stream: AudioStream = load(path)
		if stream == null:
			continue
		var player := AudioStreamPlayer.new()
		player.stream = stream
		player.volume_db = -8.0
		player.bus = &"Master"
		add_child(player)
		_players[sound_name] = player

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -4.0
	_bgm_player.bus = &"Master"
	_bgm_player.finished.connect(func() -> void:
		if _current_bgm != &"" and _bgm_player.stream != null:
			_bgm_player.play()
	)
	add_child(_bgm_player)

	for track_name in BGM_FILES.keys():
		var bgm_path: String = BGM_FILES[track_name]
		if not ResourceLoader.exists(bgm_path):
			continue
		var bgm_stream: AudioStream = load(bgm_path)
		if bgm_stream != null:
			_bgm_streams[track_name] = bgm_stream

func play(sound_name: StringName, volume_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	if not _players.has(sound_name):
		return
	var player: AudioStreamPlayer = _players[sound_name]
	player.volume_db = -8.0 + volume_db
	player.pitch_scale = pitch_scale
	player.play()

func play_ui_click() -> void:
	play(&"click", -6.0)

func play_bgm(track_name: StringName, volume_db: float = -4.0) -> void:
	if _bgm_player == null or not _bgm_streams.has(track_name):
		return
	if _current_bgm == track_name and _bgm_player.playing:
		return
	_current_bgm = track_name
	_bgm_player.stream = _bgm_streams[track_name]
	_bgm_player.volume_db = volume_db
	_bgm_player.play()

func stop_bgm() -> void:
	_current_bgm = &""
	if _bgm_player != null:
		_bgm_player.stop()
