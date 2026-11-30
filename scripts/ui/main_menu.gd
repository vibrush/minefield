extends Control

const GRASS_TILESET := preload("res://assets/sprites/pixel_topdown/TX Tileset Grass.png")
const STONE_TILESET := preload("res://assets/sprites/pixel_topdown/TX Tileset Stone Ground.png")
const P1_PREVIEW_TEX := preload("res://assets/sprites/mafia/Red_Idle_Front_Down.png")
const P2_PREVIEW_TEX := preload("res://assets/sprites/mafia/Blue_Idle_Left.png")

var _difficulty_overlay: Control
var _manual_overlay: Control
var _deploy_button: Button
var _difficulty_first_button: Button
var _manual_back_button: Button
var _menu_buttons: Array[Button] = []
var _click_player: AudioStreamPlayer
var _bgm_player: AudioStreamPlayer

func _ready() -> void:
	theme = UITheme.base_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_setup_click_audio()
	_setup_bgm_audio()
	_build_background()
	_build_main_content()
	_build_difficulty_overlay()
	_build_manual_overlay()
	if _deploy_button != null:
		_deploy_button.grab_focus()

func _setup_click_audio() -> void:
	if not ResourceLoader.exists("res://assets/audio/click.wav"):
		return
	var stream: AudioStream = load("res://assets/audio/click.wav")
	if stream == null:
		return
	_click_player = AudioStreamPlayer.new()
	_click_player.stream = stream
	_click_player.volume_db = -14.0
	add_child(_click_player)

func _setup_bgm_audio() -> void:
	if not ResourceLoader.exists("res://assets/audio/bgm_menu.wav"):
		return
	var stream: AudioStream = load("res://assets/audio/bgm_menu.wav")
	if stream == null:
		return
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.stream = stream
	_bgm_player.volume_db = -4.0
	_bgm_player.bus = &"Master"
	_bgm_player.finished.connect(func() -> void:
		if _bgm_player != null and is_inside_tree():
			_bgm_player.play()
	)
	add_child(_bgm_player)
	_bgm_player.play()

func _play_click() -> void:
	if _click_player != null:
		_click_player.play()

func _bind_click(button: Button) -> void:
	button.pressed.connect(_play_click)

func _build_background() -> void:
	var bg := Control.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.draw.connect(func() -> void:
		var w := bg.size.x
		var h := bg.size.y
		bg.draw_rect(Rect2(0.0, 0.0, w, h), Color("#050605"), true)
		# Subtle dark forest-green tint on the right where the arena preview sits
		bg.draw_circle(Vector2(w * 0.76, h * 0.50), h * 0.55, Color(0.06, 0.14, 0.06, 0.28))
		# Subtle primary red-orange (#d53900) glow behind the title/preview
		bg.draw_circle(Vector2(w * 0.22, h * 0.28), h * 0.42, Color(0.835, 0.224, 0.0, 0.10))
		bg.draw_circle(Vector2(w * 0.74, h * 0.50), h * 0.34, Color(0.835, 0.224, 0.0, 0.09))
	)
	add_child(bg)

func _build_main_content() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 84)
	margin.add_theme_constant_override("margin_top", 52)
	margin.add_theme_constant_override("margin_right", 84)
	margin.add_theme_constant_override("margin_bottom", 46)
	add_child(margin)

	var main_split := HBoxContainer.new()
	main_split.add_theme_constant_override("separation", 40)
	margin.add_child(main_split)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 10)
	main_split.add_child(layout)

	layout.add_child(UITheme.make_spacer(24.0))

	var kicker := UITheme.make_label("Local Versus · Two Operators · One Keyboard", 13, UITheme.TERTIARY)
	layout.add_child(kicker)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 0)
	layout.add_child(title_row)
	var title_left := UITheme.make_label("MINE", 82, UITheme.ACCENT)
	title_left.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.92))
	title_left.add_theme_constant_override("outline_size", 10)
	title_row.add_child(title_left)
	var title_right := UITheme.make_label("FIELD", 82, UITheme.TEXT)
	title_right.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.92))
	title_right.add_theme_constant_override("outline_size", 10)
	title_row.add_child(title_right)

	var subtitle := UITheme.make_label(
		"A tactical minesweeper duel inside a smoke-choked dead sector. Read the numbers, mark the mines, and outlast the other operator.",
		15,
		UITheme.MUTED
	)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.custom_minimum_size = Vector2(500.0, 0.0)
	layout.add_child(subtitle)

	layout.add_child(UITheme.make_spacer(22.0))

	var button_column := VBoxContainer.new()
	button_column.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button_column.add_theme_constant_override("separation", 10)
	layout.add_child(button_column)

	_deploy_button = UITheme.make_button("BEGIN", 190.0)
	_deploy_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_deploy_button.pressed.connect(_open_difficulty)
	_bind_click(_deploy_button)
	button_column.add_child(_deploy_button)
	_menu_buttons.append(_deploy_button)

	var manual_button := UITheme.make_button("HELP", 190.0, UITheme.TERTIARY)
	manual_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	manual_button.pressed.connect(_open_manual)
	_bind_click(manual_button)
	button_column.add_child(manual_button)
	_menu_buttons.append(manual_button)

	var exit_button := UITheme.make_button("EXIT", 190.0, UITheme.DANGER)
	exit_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	exit_button.pressed.connect(func() -> void: get_tree().quit())
	_bind_click(exit_button)
	button_column.add_child(exit_button)
	_menu_buttons.append(exit_button)

	layout.add_child(UITheme.make_spacer(10.0))
	var focus_hint := UITheme.make_label("Press Enter to confirm, or use arrows and mouse to navigate", 11, UITheme.DIM)
	layout.add_child(focus_hint)

	# Right side: miniature in-game pixel-art tile arena preview
	var preview_center := CenterContainer.new()
	preview_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_split.add_child(preview_center)

	var preview_panel := Control.new()
	preview_panel.custom_minimum_size = Vector2(360.0, 360.0)
	preview_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview_panel.draw.connect(func() -> void:
		var cols := 6
		var rows := 6
		var tile := 56.0
		var ox := (preview_panel.size.x - cols * tile) * 0.5
		var oy := (preview_panel.size.y - rows * tile) * 0.5
		var board_rect := Rect2(ox, oy, cols * tile, rows * tile)
		preview_panel.draw_rect(board_rect.grow(8.0), Color("#080605"), true)
		preview_panel.draw_rect(board_rect.grow(5.0), Color(UITheme.ACCENT, 0.72), false, 3.0)

		var stone_src := Rect2(96.0, 96.0, 32.0, 32.0)
		var open_cells := [
			Vector2i(1, 2), Vector2i(2, 2), Vector2i(2, 3),
			Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 3),
		]
		var numbers := {
			Vector2i(2, 2): ["1", Color(0.44, 0.74, 1.0)],
			Vector2i(3, 2): ["2", Color(0.44, 0.90, 0.62)],
			Vector2i(2, 3): ["1", Color(0.44, 0.74, 1.0)],
		}
		var font := UITheme.get_font()
		for y in rows:
			for x in cols:
				var cell := Vector2i(x, y)
				var rect := Rect2(ox + x * tile + 1.0, oy + y * tile + 1.0, tile - 2.0, tile - 2.0)
				if cell in open_cells:
					preview_panel.draw_texture_rect_region(STONE_TILESET, rect, stone_src, Color(0.58, 0.60, 0.62))
					preview_panel.draw_rect(rect, Color(0.05, 0.06, 0.08, 0.45), false, 1.0)
					if numbers.has(cell):
						var num_data: Array = numbers[cell]
						var txt: String = num_data[0]
						var col: Color = num_data[1]
						var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
						var pos := rect.get_center() + Vector2(-sz.x * 0.5, sz.y * 0.34)
						preview_panel.draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 4, Color(0.04, 0.04, 0.05, 0.95))
						preview_panel.draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, col)
				else:
					var h_val: int = absi((x * 73856093) ^ (y * 19349663)) % 16
					var src := Rect2(float(h_val % 4) * 32.0, float(h_val / 4) * 32.0, 32.0, 32.0)
					preview_panel.draw_texture_rect_region(GRASS_TILESET, rect, src, Color(0.84, 0.88, 0.82))
					preview_panel.draw_rect(rect, Color(0.05, 0.08, 0.05, 0.35), false, 1.0)

		# Selected tile highlight (red/orange primary)
		var sel_rect := Rect2(ox + 3 * tile + 2.0, oy + 2 * tile + 2.0, tile - 4.0, tile - 4.0)
		preview_panel.draw_rect(sel_rect, Color(UITheme.ACCENT, 0.16), true)
		preview_panel.draw_rect(sel_rect, Color(UITheme.ACCENT, 0.92), false, 2.5)

		# Mafia P1 & P2 sprites on the mini board
		var p1_rect := Rect2(ox + 1.5 * tile - 24.0, oy + 2.5 * tile - 28.0, 48.0, 48.0)
		preview_panel.draw_texture_rect(P1_PREVIEW_TEX, p1_rect, false)
		var p2_rect := Rect2(ox + 4.5 * tile - 24.0, oy + 3.5 * tile - 28.0, 48.0, 48.0)
		preview_panel.draw_texture_rect(P2_PREVIEW_TEX, p2_rect, false)
	)
	preview_center.add_child(preview_panel)

	var footer := HBoxContainer.new()
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_top = -38.0
	footer.offset_bottom = -14.0
	footer.offset_left = 84.0
	footer.offset_right = -84.0
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(footer)
	var status := UITheme.make_label("Abandoned Urban Sector", 11, UITheme.DIM)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(status)
	var version := UITheme.make_label("Minefield v1.1", 11, UITheme.DIM)
	version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(version)

func _build_difficulty_overlay() -> void:
	_difficulty_overlay = Control.new()
	_difficulty_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_difficulty_overlay.visible = false
	add_child(_difficulty_overlay)

	_difficulty_overlay.add_child(UITheme.make_overlay(Color(0.008, 0.012, 0.018, 0.88)))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_difficulty_overlay.add_child(center)

	var panel := UITheme.make_panel(Color(0.035, 0.048, 0.063, 0.98), UITheme.BORDER_BRIGHT)
	panel.custom_minimum_size = Vector2(850.0, 0.0)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	panel.add_child(layout)

	var title := UITheme.make_header("SELECT DIFFICULTY", 30, UITheme.TERTIARY)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)

	var subtitle := UITheme.make_label(
		"Click a level card to begin. Sector size, mine count, and match duration change the risk profile.",
		12,
		UITheme.MUTED
	)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	layout.add_child(UITheme.make_spacer(8.0))
	layout.add_child(UITheme.make_separator(UITheme.BORDER, 1.0))
	layout.add_child(UITheme.make_spacer(8.0))

	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 14)
	layout.add_child(cards)

	for profile in DifficultyConfig.get_all():
		var card := _make_difficulty_card(profile)
		cards.add_child(card)
		if _difficulty_first_button == null:
			_difficulty_first_button = card

	layout.add_child(UITheme.make_spacer(8.0))
	var back_row := HBoxContainer.new()
	back_row.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(back_row)
	var back := UITheme.make_small_button("BACK", 170.0)
	back.pressed.connect(_close_overlays)
	_bind_click(back)
	back_row.add_child(back)

func _make_difficulty_card(profile: DifficultyConfig) -> Button:
	var card := Button.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.custom_minimum_size = Vector2(248.0, 260.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal_sb := UITheme.style_texture(UITheme.PAPER_PANEL_TEX, 38.0, 34.0, 38.0, 34.0, Color(0.18, 0.14, 0.12, 0.96))
	var hover_sb := UITheme.style_texture(UITheme.PAPER_PANEL_TEX, 38.0, 34.0, 38.0, 34.0, Color(0.45, 0.18, 0.10, 0.98))
	hover_sb.expand_margin_left = 4.0
	hover_sb.expand_margin_right = 4.0
	hover_sb.expand_margin_top = 4.0
	hover_sb.expand_margin_bottom = 4.0
	var pressed_sb := UITheme.style_texture(UITheme.PAPER_PANEL_TEX, 38.0, 34.0, 38.0, 34.0, Color(0.62, 0.22, 0.10, 0.98))
	card.add_theme_stylebox_override("normal", normal_sb)
	card.add_theme_stylebox_override("hover", hover_sb)
	card.add_theme_stylebox_override("focus", hover_sb)
	card.add_theme_stylebox_override("pressed", pressed_sb)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	card.add_child(margin)

	var layout := VBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override("separation", 8)
	margin.add_child(layout)

	var accent := UITheme.TERTIARY
	if profile.id == &"medium":
		accent = UITheme.ACCENT
	elif profile.id == &"hard":
		accent = UITheme.DANGER

	var name_label := UITheme.make_header(profile.display_name, 26, accent)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(name_label)

	var arena := UITheme.make_label(profile.arena_text() + " GRID", 13, UITheme.TEXT)
	arena.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(arena)

	var sep := UITheme.make_separator(UITheme.BORDER, 1.0)
	layout.add_child(sep)

	var stats := UITheme.make_label(
		"MINES      %d\nFLAGS      %d\nTIME       %s" % [
			profile.bomb_count,
			profile.flags_per_player(),
			profile.duration_text(),
		],
		12,
		UITheme.MUTED
	)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(stats)

	var description := UITheme.make_label(profile.description, 11, UITheme.DIM)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(description)

	card.pressed.connect(_start_match.bind(profile.id))
	_bind_click(card)
	return card

func _build_manual_overlay() -> void:
	_manual_overlay = Control.new()
	_manual_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_manual_overlay.visible = false
	add_child(_manual_overlay)

	_manual_overlay.add_child(UITheme.make_overlay(Color(0.008, 0.012, 0.018, 0.88)))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_manual_overlay.add_child(center)

	var panel := UITheme.make_panel(Color(0.035, 0.048, 0.063, 0.98), UITheme.BORDER_BRIGHT)
	panel.custom_minimum_size = Vector2(820.0, 0.0)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 9)
	panel.add_child(layout)

	var title := UITheme.make_header("HELP", 30, UITheme.TERTIARY)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	var subtitle := UITheme.make_label("TACTICAL EXPLORATION PROTOCOL", 11, UITheme.MUTED)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	layout.add_child(UITheme.make_spacer(6.0))
	layout.add_child(UITheme.make_separator(UITheme.BORDER, 1.0))
	layout.add_child(UITheme.make_spacer(8.0))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	layout.add_child(columns)

	var p1_panel := _make_controls_panel(
		0,
		[
			["MOVE / FACE", "W A S D"],
			["REVEAL", "Q"],
			["PLACE / REMOVE FLAG", "E"],
		]
	)
	columns.add_child(p1_panel)

	var p2_panel := _make_controls_panel(
		1,
		[
			["MOVE / FACE", "ARROW KEYS"],
			["REVEAL", "."],
			["PLACE / REMOVE FLAG", "/"],
		]
	)
	columns.add_child(p2_panel)

	layout.add_child(UITheme.make_spacer(8.0))
	var rules := UITheme.make_label(
		"Hold a direction to move; tap it once to face it. You can only interact with the tile directly ahead.\n"
		+ "Revealing or stepping on an unflagged mine costs one life; flagged mines are safe to cross.\n"
		+ "Opening a blank tile cascades through connected blanks up to numbered tiles; flags are skipped.\n"
		+ "Flags only score on real mines and remain on the board until their owner removes them.\n"
		+ "Vision is a 3x3 area. Safe numbers are remembered; mine sightings are not.\n"
		+ "ESC pauses the operation. A match ends when the timer reaches zero. Most correct flags wins.",
		12,
		UITheme.MUTED
	)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(rules)

	layout.add_child(UITheme.make_spacer(6.0))
	var back_row := HBoxContainer.new()
	back_row.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(back_row)
	var back := UITheme.make_small_button("BACK", 170.0)
	back.pressed.connect(_close_overlays)
	_bind_click(back)
	back_row.add_child(back)
	_manual_back_button = back

func _make_controls_panel(player_id: int, rows: Array) -> PanelContainer:
	var panel := UITheme.make_panel(
		Color(0.052, 0.068, 0.086, 0.92),
		Color(GameConfig.PLAYER_COLORS[player_id], 0.45)
	)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	panel.add_child(layout)

	var title := UITheme.make_header(
		"P%d // %s" % [player_id + 1, GameConfig.PLAYER_NAMES[player_id]],
		17,
		GameConfig.PLAYER_COLORS[player_id]
	)
	layout.add_child(title)

	for row in rows:
		var line := HBoxContainer.new()
		var action := UITheme.make_label(row[0], 11, UITheme.MUTED)
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(action)
		var key := UITheme.make_label(row[1], 11, UITheme.TEXT)
		line.add_child(key)
		layout.add_child(line)
	return panel

func _open_difficulty() -> void:
	_close_overlays()
	_set_menu_focus_enabled(false)
	_difficulty_overlay.visible = true
	if _difficulty_first_button != null:
		_difficulty_first_button.grab_focus()

func _open_manual() -> void:
	_close_overlays()
	_set_menu_focus_enabled(false)
	_manual_overlay.visible = true
	if _manual_back_button != null:
		_manual_back_button.grab_focus()

func _close_overlays() -> void:
	_difficulty_overlay.visible = false
	_manual_overlay.visible = false
	_set_menu_focus_enabled(true)
	if _deploy_button != null:
		_deploy_button.grab_focus()

func _set_menu_focus_enabled(value: bool) -> void:
	for button in _menu_buttons:
		button.focus_mode = Control.FOCUS_ALL if value else Control.FOCUS_NONE

func _start_match(profile_id: StringName) -> void:
	GameSettings.selected_difficulty = profile_id
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _difficulty_overlay.visible or _manual_overlay.visible:
			_close_overlays()
			get_viewport().set_input_as_handled()
