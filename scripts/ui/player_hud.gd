class_name PlayerHUD
extends PanelContainer

var player: PlayerState
var _score := 0
var _respawn_seconds := 0

var _name_label: Label
var _status_label: Label
var _flags_label: Label
var _placed_label: Label
var _position_label: Label
var _shield_label: Label
var _controls_label: Label
var _accent_bar: ColorRect
var _life_pips: Array[ColorRect] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_paper_style(Color(0.22, 0.18, 0.15, 0.95))
	_build()

func _apply_paper_style(tint: Color) -> void:
	var sb := UITheme.style_texture(
		UITheme.PAPER_PANEL_TEX,
		34.0, 28.0, 34.0, 28.0,
		tint
	)
	sb.content_margin_left = 22.0
	sb.content_margin_right = 22.0
	sb.content_margin_top = 14.0
	sb.content_margin_bottom = 14.0
	add_theme_stylebox_override("panel", sb)

func _build() -> void:
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 5)
	add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)

	_name_label = UITheme.make_label("PLAYER 1", 16, GameConfig.PLAYER_COLORS[0], true)
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_name_label)

	_status_label = UITheme.make_label("ACTIVE", 11, UITheme.SUCCESS)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_status_label)

	_accent_bar = UITheme.make_separator(Color(GameConfig.PLAYER_COLORS[0], 0.55), 1.0)
	layout.add_child(_accent_bar)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 10)
	layout.add_child(stats)

	var lives_caption := UITheme.make_label("LIVES", 11, UITheme.MUTED)
	stats.add_child(lives_caption)

	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 4)
	pips.alignment = BoxContainer.ALIGNMENT_BEGIN
	stats.add_child(pips)
	for pip_index in GameConfig.STARTING_LIVES:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(14.0, 10.0)
		pip.color = UITheme.DANGER
		pips.add_child(pip)
		_life_pips.append(pip)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(spacer)

	_placed_label = UITheme.make_label("PLACED 00", 12, UITheme.TERTIARY)
	stats.add_child(_placed_label)
	_flags_label = UITheme.make_label("LEFT 00", 12, UITheme.TEXT)
	stats.add_child(_flags_label)

	var detail_row := HBoxContainer.new()
	layout.add_child(detail_row)
	_position_label = UITheme.make_label("POS 00,00  ·  FACE E", 11, UITheme.MUTED)
	_position_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_row.add_child(_position_label)
	_shield_label = UITheme.make_label("SHIELD READY", 11, UITheme.CYAN)
	_shield_label.visible = false
	detail_row.add_child(_shield_label)

	layout.add_child(UITheme.make_separator(Color(0.55, 0.42, 0.32, 0.32), 1.0))
	_controls_label = UITheme.make_label("", 11, UITheme.DIM)
	layout.add_child(_controls_label)

func setup(p_player: PlayerState, score_manager: ScoreManager) -> void:
	player = p_player
	_score = score_manager.score_for(player.id)
	var panel_tint := (
		Color(0.25, 0.17, 0.14, 0.95)
		if player.id == 0
		else Color(0.16, 0.20, 0.22, 0.95)
	)
	_apply_paper_style(panel_tint)
	_name_label.text = player.display_name
	_name_label.add_theme_color_override("font_color", player.color)
	_accent_bar.color = Color(player.color, 0.55)
	_controls_label.text = (
		"WASD Move  ·  Q Reveal  ·  E Flag"
		if player.id == 0
		else "Arrows Move  ·  . Reveal  ·  / Flag"
	)
	update_display(score_manager)

func update_display(score_manager: ScoreManager) -> void:
	if player == null:
		return
	# Keep real bomb-match score hidden during play so players cannot probe tiles by watching score ticks.
	_score = score_manager.score_for(player.id)
	var flags_placed := maxi(0, player.flags_total - player.flags_available)
	_placed_label.text = "PLACED %02d" % flags_placed
	_flags_label.text = "LEFT %02d" % player.flags_available
	_position_label.text = "POS %02d,%02d  ·  FACE %s" % [
		player.cell.x, player.cell.y, player.facing_name()
	]
	_shield_label.visible = player.respawn_protection > 0 and not player.is_eliminated

	if player.is_eliminated:
		_status_label.text = "RESPAWN %ds" % maxi(1, _respawn_seconds)
		_status_label.add_theme_color_override("font_color", UITheme.DANGER)
		_name_label.modulate = Color(1.0, 1.0, 1.0, 0.62)
	else:
		_status_label.text = "ACTIVE"
		_status_label.add_theme_color_override("font_color", UITheme.SUCCESS)
		_name_label.modulate = Color.WHITE

	for pip_index in _life_pips.size():
		var pip := _life_pips[pip_index]
		if pip_index < player.lives:
			pip.color = UITheme.CYAN if player.respawn_protection > 0 else UITheme.DANGER
		else:
			pip.color = Color(0.20, 0.16, 0.14, 0.85)

func set_respawn_seconds(seconds_left: int) -> void:
	_respawn_seconds = seconds_left
	if player != null and player.is_eliminated:
		_status_label.text = "RESPAWN %ds" % maxi(1, seconds_left)
