class_name GameHUD
extends CanvasLayer

signal pause_resume_requested
signal pause_restart_requested
signal pause_menu_requested
signal quit_requested
signal rematch_requested
signal result_menu_requested

const PLAYER_HUD_SCENE := preload("res://scenes/ui/player_hud.tscn")
const PAUSE_MENU_SCENE := preload("res://scenes/ui/pause_menu.tscn")
const RESULT_SCREEN_SCENE := preload("res://scenes/ui/result_screen.tscn")

var _root: Control
var _player_huds: Array[PlayerHUD] = []
var _flashes: Array[ColorRect] = []
var _announcements: Array[Label] = []
var _announcement_tweens: Array[Tween] = []
var _flash_tweens: Array[Tween] = []
var _timer_label: Label
var _timer_caption: Label
var _status_label: Label
var _difficulty_label: Label
var _arena_label: Label
var _pause_menu: PauseMenu
var _result_screen: ResultScreen
var _score_manager: ScoreManager
var _difficulty: DifficultyConfig
var _last_displayed_second := -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	_build()

func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	for player_id in GameConfig.PLAYER_COUNT:
		var flash := ColorRect.new()
		flash.color = Color(0.0, 0.0, 0.0, 0.0)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flash.anchor_top = 0.0
		flash.anchor_bottom = 1.0
		flash.anchor_left = 0.0 if player_id == 0 else 0.5
		flash.anchor_right = 0.5 if player_id == 0 else 1.0
		_root.add_child(flash)
		_flashes.append(flash)
		_flash_tweens.append(null)

	for player_id in GameConfig.PLAYER_COUNT:
		var outer_frame := Panel.new()
		outer_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		outer_frame.anchor_top = 0.0
		outer_frame.anchor_bottom = 1.0
		outer_frame.anchor_left = 0.0 if player_id == 0 else 0.5
		outer_frame.anchor_right = 0.5 if player_id == 0 else 1.0
		outer_frame.offset_top = 4.0
		outer_frame.offset_bottom = -4.0
		outer_frame.offset_left = 4.0 if player_id == 0 else 2.0
		outer_frame.offset_right = -2.0 if player_id == 0 else -4.0
		var outer_style := UITheme.style_box(
			Color(0.0, 0.0, 0.0, 0.0),
			Color("#3b2d22"),
			4,
			14
		)
		outer_style.content_margin_left = 0.0
		outer_style.content_margin_right = 0.0
		outer_style.content_margin_top = 0.0
		outer_style.content_margin_bottom = 0.0
		outer_frame.add_theme_stylebox_override("panel", outer_style)
		_root.add_child(outer_frame)

		var inner_frame := Panel.new()
		inner_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner_frame.offset_left = 4.0
		inner_frame.offset_top = 4.0
		inner_frame.offset_right = -4.0
		inner_frame.offset_bottom = -4.0
		var inner_style := UITheme.style_box(
			Color(0.0, 0.0, 0.0, 0.0),
			Color(GameConfig.PLAYER_COLORS[player_id], 0.78),
			2,
			11
		)
		inner_style.content_margin_left = 0.0
		inner_style.content_margin_right = 0.0
		inner_style.content_margin_top = 0.0
		inner_style.content_margin_bottom = 0.0
		inner_frame.add_theme_stylebox_override("panel", inner_style)
		outer_frame.add_child(inner_frame)

	for player_id in GameConfig.PLAYER_COUNT:
		var hud := PLAYER_HUD_SCENE.instantiate() as PlayerHUD
		hud.anchor_top = 0.0
		hud.anchor_bottom = 0.0
		hud.offset_top = 12.0
		hud.offset_bottom = 148.0
		if player_id == 0:
			hud.anchor_left = 0.0
			hud.anchor_right = 0.0
			hud.offset_left = 14.0
			hud.offset_right = 342.0
		else:
			hud.anchor_left = 1.0
			hud.anchor_right = 1.0
			hud.offset_left = -342.0
			hud.offset_right = -14.0
		_root.add_child(hud)
		_player_huds.append(hud)

	var top_center := CenterContainer.new()
	top_center.anchor_left = 0.5
	top_center.anchor_right = 0.5
	top_center.offset_left = -205.0
	top_center.offset_right = 205.0
	top_center.offset_top = 12.0
	top_center.offset_bottom = 96.0
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(top_center)

	var top_panel := PanelContainer.new()
	top_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var top_sb := UITheme.style_texture(
		UITheme.PAPER_PANEL_TEX,
		34.0, 26.0, 34.0, 26.0,
		Color(0.23, 0.18, 0.15, 0.96)
	)
	top_sb.content_margin_left = 28.0
	top_sb.content_margin_right = 28.0
	top_sb.content_margin_top = 12.0
	top_sb.content_margin_bottom = 12.0
	top_panel.add_theme_stylebox_override("panel", top_sb)
	top_panel.custom_minimum_size = Vector2(396.0, 82.0)
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_center.add_child(top_panel)

	var top_layout := HBoxContainer.new()
	top_layout.alignment = BoxContainer.ALIGNMENT_CENTER
	top_layout.add_theme_constant_override("separation", 18)
	top_layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_panel.add_child(top_layout)

	var left_info := VBoxContainer.new()
	left_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_info.alignment = BoxContainer.ALIGNMENT_CENTER
	left_info.add_theme_constant_override("separation", 2)
	top_layout.add_child(left_info)
	_difficulty_label = UITheme.make_label("CLASSIC · MEDIUM", 12, UITheme.TERTIARY, true)
	left_info.add_child(_difficulty_label)
	_arena_label = UITheme.make_label("16 × 16 · 40 MINES", 11, UITheme.MUTED)
	left_info.add_child(_arena_label)

	var timer_box := VBoxContainer.new()
	timer_box.alignment = BoxContainer.ALIGNMENT_CENTER
	timer_box.add_theme_constant_override("separation", 0)
	top_layout.add_child(timer_box)
	_timer_caption = UITheme.make_label("TIME", 10, UITheme.DIM)
	_timer_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_box.add_child(_timer_caption)
	_timer_label = UITheme.make_label("05:00", 26, UITheme.TEXT, true)
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_box.add_child(_timer_label)

	var right_info := VBoxContainer.new()
	right_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_info.alignment = BoxContainer.ALIGNMENT_CENTER
	right_info.add_theme_constant_override("separation", 2)
	top_layout.add_child(right_info)
	var status_caption := UITheme.make_label("MATCH", 10, UITheme.DIM)
	status_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right_info.add_child(status_caption)
	_status_label = UITheme.make_label("LIVE", 13, UITheme.SUCCESS, true)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right_info.add_child(_status_label)

	for player_id in GameConfig.PLAYER_COUNT:
		var announcement := UITheme.make_label("", 17, UITheme.TEXT)
		announcement.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		announcement.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		announcement.mouse_filter = Control.MOUSE_FILTER_IGNORE
		announcement.anchor_top = 1.0
		announcement.anchor_bottom = 1.0
		announcement.offset_top = -160.0
		announcement.offset_bottom = -104.0
		if player_id == 0:
			announcement.anchor_left = 0.0
			announcement.anchor_right = 0.5
			announcement.offset_left = 24.0
			announcement.offset_right = -24.0
		else:
			announcement.anchor_left = 0.5
			announcement.anchor_right = 1.0
			announcement.offset_left = 24.0
			announcement.offset_right = -24.0
		announcement.modulate = Color(1.0, 1.0, 1.0, 0.0)
		_root.add_child(announcement)
		_announcements.append(announcement)
		_announcement_tweens.append(null)

	_pause_menu = PAUSE_MENU_SCENE.instantiate() as PauseMenu
	_root.add_child(_pause_menu)
	_pause_menu.resume_pressed.connect(func() -> void: pause_resume_requested.emit())
	_pause_menu.restart_pressed.connect(func() -> void: pause_restart_requested.emit())
	_pause_menu.menu_pressed.connect(func() -> void: pause_menu_requested.emit())
	_pause_menu.quit_pressed.connect(func() -> void: quit_requested.emit())

	_result_screen = RESULT_SCREEN_SCENE.instantiate() as ResultScreen
	_root.add_child(_result_screen)
	_result_screen.rematch_pressed.connect(func() -> void: rematch_requested.emit())
	_result_screen.menu_pressed.connect(func() -> void: result_menu_requested.emit())

func setup(
	players: Array[PlayerState],
	score_manager: ScoreManager,
	difficulty: DifficultyConfig
) -> void:
	_score_manager = score_manager
	_difficulty = difficulty
	_difficulty_label.text = "CLASSIC · %s" % difficulty.display_name
	_arena_label.text = "%s · %d MINES" % [difficulty.arena_text(), difficulty.bomb_count]
	for player_id in _player_huds.size():
		_player_huds[player_id].setup(players[player_id], score_manager)
	refresh_players()
	set_timer(difficulty.duration_seconds)

func refresh_players() -> void:
	if _score_manager == null:
		return
	for player_hud in _player_huds:
		player_hud.update_display(_score_manager)

func set_respawn_seconds(player_id: int, seconds_left: int) -> void:
	if player_id >= 0 and player_id < _player_huds.size():
		_player_huds[player_id].set_respawn_seconds(seconds_left)

func set_timer(remaining_seconds: float) -> void:
	if _timer_label == null:
		return
	var seconds := maxi(0, ceili(remaining_seconds))
	if seconds == _last_displayed_second:
		return
	_last_displayed_second = seconds
	var minutes := seconds / 60
	var remainder := seconds % 60
	_timer_label.text = "%02d:%02d" % [minutes, remainder]
	_timer_label.add_theme_color_override(
		"font_color",
		UITheme.DANGER if seconds <= 30 else UITheme.TEXT
	)
	_timer_caption.add_theme_color_override(
		"font_color",
		UITheme.DANGER if seconds <= 30 else UITheme.DIM
	)

func set_match_status(text_value: String, color_value: Color = UITheme.SUCCESS) -> void:
	_status_label.text = text_value
	_status_label.add_theme_color_override("font_color", color_value)

func announce(player_id: int, message: String, color_value: Color = UITheme.TEXT, duration: float = 1.8) -> void:
	if player_id < 0 or player_id >= _announcements.size():
		return
	var label := _announcements[player_id]
	label.text = message
	label.add_theme_color_override("font_color", color_value)
	label.modulate = Color(1.0, 1.0, 1.0, 1.0)

	if _announcement_tweens[player_id] != null:
		_announcement_tweens[player_id].kill()
	var tween := create_tween()
	tween.tween_interval(maxf(0.1, duration - 0.55))
	tween.tween_property(label, "modulate:a", 0.0, 0.55)
	_announcement_tweens[player_id] = tween

func flash_player(player_id: int, color_value: Color = UITheme.DANGER, strength: float = 0.28) -> void:
	if player_id < 0 or player_id >= _flashes.size():
		return
	var flash := _flashes[player_id]
	flash.color = Color(color_value, strength)
	if _flash_tweens[player_id] != null:
		_flash_tweens[player_id].kill()
	var tween := create_tween()
	tween.tween_property(flash, "color", Color(color_value, 0.0), 0.5)
	_flash_tweens[player_id] = tween

func show_pause(show_value: bool) -> void:
	if _pause_menu == null:
		return
	if show_value:
		_pause_menu.open()
	else:
		_pause_menu.close()

func show_result(data: Dictionary) -> void:
	if _result_screen != null:
		_result_screen.show_result(data)

func split_half_width() -> float:
	return _root.size.x * 0.5
