extends Control

const MENU_BG_SHADER := preload("res://shaders/menu_background.gdshader")
const GRASS_TILESET := preload("res://assets/sprites/pixel_topdown/TX Tileset Grass.png")
const STONE_TILESET := preload("res://assets/sprites/pixel_topdown/TX Tileset Stone Ground.png")
const WALL_TILESET := preload("res://assets/sprites/pixel_topdown/TX Tileset Wall.png")
const P1_DOWN_TEX := preload("res://assets/sprites/mafia/Red_Idle_Front_Down.png")
const P1_UP_TEX := preload("res://assets/sprites/mafia/Red_Idle_Back_Up.png")
const P1_LEFT_TEX := preload("res://assets/sprites/mafia/Red_Idle_Left.png")
const P1_RIGHT_TEX := preload("res://assets/sprites/mafia/Red_Idle_Right.png")
const P2_LEFT_TEX := preload("res://assets/sprites/mafia/Blue_Idle_Left.png")

const STONE_SAFE_SRC := Rect2(96.0, 96.0, 32.0, 32.0)
const WALL_CAP_SRC := Rect2(64.0, 192.0, 32.0, 32.0)
const WALL_BODY_SRC := Rect2(64.0, 224.0, 32.0, 32.0)

const TUTORIAL_STEPS: Array[Dictionary] = [
	{
		"title": "1. Face & Move",
		"summary": "Your character interacts only with the single tile directly in front of them.",
		"bullets": [
			"Tap a direction key once to turn without stepping.",
			"Hold a direction key (0.18s) to walk across the grid.",
			"Watch the highlighted square ahead before acting.",
		],
		"keys": "P1: W A S D    ·    P2: Arrow Keys",
	},
	{
		"title": "2. Reveal Tiles & Read Numbers",
		"summary": "Open covered grass tiles to gather clues about nearby mines.",
		"bullets": [
			"Press Reveal to inspect the tile right in front of you.",
			"A number counts hidden mines in the 8 surrounding tiles.",
			"Blank (0) tiles auto-open connected safe zones up to numbers.",
		],
		"keys": "P1: Q (Reveal)    ·    P2: . (Reveal)",
	},
	{
		"title": "3. Flag Suspected Mines",
		"summary": "Use deduction to plant flags on hidden mines and earn points.",
		"bullets": [
			"Press Flag on an unrevealed tile to place or remove your flag.",
			"Flagged mines are safe to walk across and stay on the board.",
			"Only flags on real mines score, revealed at the end of the match.",
		],
		"keys": "P1: E (Flag)    ·    P2: / (Flag)",
	},
	{
		"title": "4. Fog of War & Three Lives",
		"summary": "Both players share one board but explore through separate 3x3 vision.",
		"bullets": [
			"Safe numbers stay remembered; mine sightings vanish outside vision.",
			"Revealing or stepping on an unflagged mine costs 1 of 3 lives.",
			"At 0 lives, all your flags clear and you respawn in 3s with 1 reveal shield.",
		],
		"keys": "Enemy flags appear only inside your 3x3 vision",
	},
	{
		"title": "5. Win Classic Mode",
		"summary": "Out-think your rival on one keyboard before the countdown ends.",
		"bullets": [
			"You cannot step onto your rival's tile or remove their flags.",
			"Live HUD shows flags placed; true scores unlock when time hits 00:00.",
			"Player with the most correct mine flags wins. Press Esc anytime to pause.",
		],
		"keys": "Pick Easy (10x10), Medium (16x16), or Hard (20x24)",
	},
]

var _difficulty_overlay: Control
var _tutorial_overlay: Control
var _manual_overlay: Control
var _deploy_button: Button
var _difficulty_first_button: Button
var _manual_back_button: Button
var _menu_buttons: Array[Button] = []
var _click_player: AudioStreamPlayer
var _bgm_player: AudioStreamPlayer

var _preview_panel: Control
var _preview_time := 0.0

var _tutorial_step := 0
var _tutorial_time := 0.0
var _tutorial_canvas: Control
var _tutorial_step_badge: Label
var _tutorial_title_label: Label
var _tutorial_summary_label: Label
var _tutorial_bullets_label: Label
var _tutorial_keys_label: Label
var _tutorial_prev_button: Button
var _tutorial_next_button: Button
var _tutorial_pips: Array[ColorRect] = []

func _ready() -> void:
	theme = UITheme.base_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_setup_click_audio()
	_setup_bgm_audio()
	_build_background()
	_build_main_content()
	_build_difficulty_overlay()
	_build_tutorial_overlay()
	_build_manual_overlay()
	set_process(true)
	if _deploy_button != null:
		_deploy_button.grab_focus()

func _process(delta: float) -> void:
	_preview_time += delta
	if _preview_panel != null and not _any_overlay_open():
		_preview_panel.queue_redraw()
	if _tutorial_overlay != null and _tutorial_overlay.visible:
		_tutorial_time += delta
		if _tutorial_canvas != null:
			_tutorial_canvas.queue_redraw()

func _any_overlay_open() -> bool:
	return (
		(_difficulty_overlay != null and _difficulty_overlay.visible)
		or (_tutorial_overlay != null and _tutorial_overlay.visible)
		or (_manual_overlay != null and _manual_overlay.visible)
	)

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
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.color = Color("#080706")
	var mat := ShaderMaterial.new()
	mat.shader = MENU_BG_SHADER
	bg.material = mat
	add_child(bg)

func _build_main_content() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 84)
	margin.add_theme_constant_override("margin_top", 56)
	margin.add_theme_constant_override("margin_right", 84)
	margin.add_theme_constant_override("margin_bottom", 46)
	add_child(margin)

	var main_split := HBoxContainer.new()
	main_split.add_theme_constant_override("separation", 44)
	margin.add_child(main_split)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 10)
	main_split.add_child(layout)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 0)
	layout.add_child(title_row)
	var title_left := UITheme.make_label("MINE", 80, UITheme.ACCENT, true)
	title_left.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.94))
	title_left.add_theme_constant_override("outline_size", 8)
	title_row.add_child(title_left)
	var title_right := UITheme.make_label("FIELD", 80, UITheme.TEXT, true)
	title_right.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.94))
	title_right.add_theme_constant_override("outline_size", 8)
	title_row.add_child(title_right)

	var subtitle := UITheme.make_label(
		"Local two-player minesweeper duel on one keyboard. Read the numbers, flag hidden mines through the fog, and finish ahead when time runs out.",
		15,
		UITheme.MUTED
	)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.custom_minimum_size = Vector2(500.0, 0.0)
	layout.add_child(subtitle)

	layout.add_child(UITheme.make_spacer(18.0))

	var button_column := VBoxContainer.new()
	button_column.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button_column.add_theme_constant_override("separation", 10)
	layout.add_child(button_column)

	_deploy_button = UITheme.make_button("PLAY CLASSIC", 220.0, UITheme.ACCENT)
	_deploy_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_deploy_button.pressed.connect(_open_difficulty)
	_bind_click(_deploy_button)
	button_column.add_child(_deploy_button)
	_menu_buttons.append(_deploy_button)

	var tutorial_button := UITheme.make_button("TUTORIAL", 220.0, UITheme.TERTIARY)
	tutorial_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tutorial_button.pressed.connect(_open_tutorial)
	_bind_click(tutorial_button)
	button_column.add_child(tutorial_button)
	_menu_buttons.append(tutorial_button)

	var manual_button := UITheme.make_button("CONTROLS", 220.0, UITheme.TERTIARY)
	manual_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	manual_button.pressed.connect(_open_manual)
	_bind_click(manual_button)
	button_column.add_child(manual_button)
	_menu_buttons.append(manual_button)

	var exit_button := UITheme.make_button("EXIT", 220.0, UITheme.DANGER)
	exit_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	exit_button.pressed.connect(func() -> void: get_tree().quit())
	_bind_click(exit_button)
	button_column.add_child(exit_button)
	_menu_buttons.append(exit_button)

	layout.add_child(UITheme.make_spacer(8.0))
	var focus_hint := UITheme.make_label("Arrow keys + Enter or click to navigate", 12, UITheme.DIM)
	layout.add_child(focus_hint)

	# Right side: miniature animated in-game pixel-art arena preview
	var preview_center := CenterContainer.new()
	preview_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_split.add_child(preview_center)

	_preview_panel = Control.new()
	_preview_panel.custom_minimum_size = Vector2(380.0, 380.0)
	_preview_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_preview_panel.draw.connect(_draw_menu_preview)
	preview_center.add_child(_preview_panel)

	var footer := HBoxContainer.new()
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_top = -34.0
	footer.offset_bottom = -12.0
	footer.offset_left = 84.0
	footer.offset_right = -84.0
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(footer)
	var status := UITheme.make_label("2P Local Versus · One Keyboard · Split-Screen", 12, UITheme.DIM)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(status)
	var version := UITheme.make_label("Minefield v1.2", 12, UITheme.DIM)
	version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(version)

func _draw_menu_preview() -> void:
	var cols := 6
	var rows := 6
	var tile := 54.0
	var ox := (_preview_panel.size.x - cols * tile) * 0.5
	var oy := (_preview_panel.size.y - rows * tile) * 0.5
	var board_rect := Rect2(ox, oy, cols * tile, rows * tile)

	_preview_panel.draw_rect(board_rect.grow(14.0), Color("#0b0a09"), true)
	_draw_mini_walls(_preview_panel, ox, oy, cols, rows, tile, 14.0)
	_preview_panel.draw_rect(board_rect.grow(2.0), Color(UITheme.ACCENT, 0.72), false, 2.5)

	var open_cells := [
		Vector2i(1, 2), Vector2i(2, 2), Vector2i(2, 3),
		Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 3),
	]
	var numbers := {
		Vector2i(2, 2): ["1", Color(0.44, 0.74, 1.0)],
		Vector2i(3, 2): ["2", Color(0.44, 0.90, 0.62)],
		Vector2i(2, 3): ["1", Color(0.44, 0.74, 1.0)],
	}
	for y in rows:
		for x in cols:
			var cell := Vector2i(x, y)
			var rect := Rect2(ox + x * tile + 1.0, oy + y * tile + 1.0, tile - 2.0, tile - 2.0)
			if cell in open_cells:
				_draw_mini_stone(_preview_panel, rect)
				if numbers.has(cell):
					var num_data: Array = numbers[cell]
					_draw_mini_number(_preview_panel, rect, str(num_data[0]), num_data[1], 24)
			else:
				_draw_mini_grass(_preview_panel, rect, x, y)

	var pulse := sin(_preview_time * 4.5) * 0.5 + 0.5
	var sel_rect := Rect2(ox + 2 * tile + 2.0, oy + 2 * tile + 2.0, tile - 4.0, tile - 4.0).grow(-1.0 + pulse * 1.5)
	_preview_panel.draw_rect(sel_rect, Color(GameConfig.PLAYER_COLORS[0], 0.10 + pulse * 0.12), true)
	_preview_panel.draw_rect(sel_rect, Color(GameConfig.PLAYER_COLORS[0], 0.72 + pulse * 0.25), false, 2.2)

	# Animated sample flags on suspected mines
	_draw_mini_flag(_preview_panel, Vector2(ox + 2.5 * tile, oy + 1.5 * tile), GameConfig.PLAYER_COLORS[0], _preview_time)
	_draw_mini_flag(_preview_panel, Vector2(ox + 4.5 * tile, oy + 2.5 * tile), GameConfig.PLAYER_COLORS[1], _preview_time + 1.4)

	var bob := sin(_preview_time * 4.0) * 1.5
	var p1_rect := Rect2(ox + 1.5 * tile - 23.0, oy + 2.5 * tile - 27.0 + bob * 0.5, 46.0, 46.0)
	_preview_panel.draw_texture_rect(P1_RIGHT_TEX, p1_rect, false)
	var p2_rect := Rect2(ox + 4.5 * tile - 23.0, oy + 3.5 * tile - 27.0 - bob * 0.5, 46.0, 46.0)
	_preview_panel.draw_texture_rect(P2_LEFT_TEX, p2_rect, false)

func _build_difficulty_overlay() -> void:
	_difficulty_overlay = Control.new()
	_difficulty_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_difficulty_overlay.visible = false
	add_child(_difficulty_overlay)

	_difficulty_overlay.add_child(UITheme.make_overlay(Color(0.008, 0.008, 0.010, 0.88)))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_difficulty_overlay.add_child(center)

	var panel := UITheme.make_panel(Color(0.22, 0.18, 0.15, 0.98), UITheme.BORDER_BRIGHT)
	panel.custom_minimum_size = Vector2(850.0, 0.0)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	panel.add_child(layout)

	var title := UITheme.make_header("SELECT DIFFICULTY", 30, UITheme.TERTIARY)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)

	var subtitle := UITheme.make_label(
		"Choose board size, mine count, and timer length for Classic 2P mode.",
		13,
		UITheme.MUTED
	)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	layout.add_child(UITheme.make_spacer(6.0))
	layout.add_child(UITheme.make_separator(UITheme.BORDER, 1.0))
	layout.add_child(UITheme.make_spacer(6.0))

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
		"Mines: %d  ·  Flags: %d\nTimer: %s" % [
			profile.bomb_count,
			profile.flags_per_player(),
			profile.duration_text(),
		],
		13,
		UITheme.MUTED
	)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(stats)

	var description := UITheme.make_label(profile.description, 12, UITheme.DIM)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(description)

	card.pressed.connect(_start_match.bind(profile.id))
	_bind_click(card)
	return card

func _build_tutorial_overlay() -> void:
	_tutorial_overlay = Control.new()
	_tutorial_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tutorial_overlay.visible = false
	add_child(_tutorial_overlay)

	_tutorial_overlay.add_child(UITheme.make_overlay(Color(0.008, 0.008, 0.010, 0.88)))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tutorial_overlay.add_child(center)

	var panel := UITheme.make_panel(Color(0.22, 0.18, 0.15, 0.98), UITheme.BORDER_BRIGHT)
	panel.custom_minimum_size = Vector2(920.0, 0.0)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	var header_row := HBoxContainer.new()
	layout.add_child(header_row)
	var heading := UITheme.make_header("HOW TO PLAY CLASSIC", 26, UITheme.TERTIARY)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(heading)

	_tutorial_step_badge = UITheme.make_label("STEP 1 OF 5", 13, UITheme.MUTED)
	_tutorial_step_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header_row.add_child(_tutorial_step_badge)

	var pip_row := HBoxContainer.new()
	pip_row.add_theme_constant_override("separation", 6)
	layout.add_child(pip_row)
	_tutorial_pips.clear()
	for _i in TUTORIAL_STEPS.size():
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(0.0, 4.0)
		pip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pip.color = UITheme.BORDER
		pip_row.add_child(pip)
		_tutorial_pips.append(pip)

	layout.add_child(UITheme.make_spacer(2.0))

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 28)
	layout.add_child(body)

	_tutorial_canvas = Control.new()
	_tutorial_canvas.custom_minimum_size = Vector2(310.0, 310.0)
	_tutorial_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tutorial_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tutorial_canvas.draw.connect(_draw_tutorial_demo)
	body.add_child(_tutorial_canvas)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 12)
	body.add_child(info)

	_tutorial_title_label = UITheme.make_header("", 22, UITheme.TEXT)
	info.add_child(_tutorial_title_label)

	_tutorial_summary_label = UITheme.make_label("", 15, UITheme.TERTIARY)
	_tutorial_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_tutorial_summary_label)

	info.add_child(UITheme.make_separator(UITheme.BORDER, 1.0))

	_tutorial_bullets_label = UITheme.make_label("", 14, UITheme.MUTED)
	_tutorial_bullets_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_tutorial_bullets_label)

	var key_box := PanelContainer.new()
	key_box.add_theme_stylebox_override("panel", UITheme.style_box(
		Color(0.09, 0.07, 0.06, 0.92),
		Color(UITheme.BORDER, 0.9),
		1,
		6
	))
	info.add_child(key_box)
	_tutorial_keys_label = UITheme.make_label("", 13, UITheme.TEXT)
	_tutorial_keys_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key_box.add_child(_tutorial_keys_label)

	layout.add_child(UITheme.make_spacer(4.0))
	layout.add_child(UITheme.make_separator(UITheme.BORDER, 1.0))

	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 12)
	layout.add_child(nav)

	_tutorial_prev_button = UITheme.make_small_button("PREVIOUS", 150.0, UITheme.TERTIARY)
	_tutorial_prev_button.pressed.connect(_prev_tutorial_step)
	_bind_click(_tutorial_prev_button)
	nav.add_child(_tutorial_prev_button)

	var close_btn := UITheme.make_small_button("CLOSE", 130.0, UITheme.DANGER)
	close_btn.pressed.connect(_close_overlays)
	_bind_click(close_btn)
	nav.add_child(close_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_child(spacer)

	var nav_hint := UITheme.make_label("Left / Right arrows switch steps", 12, UITheme.DIM)
	nav_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nav.add_child(nav_hint)

	_tutorial_next_button = UITheme.make_small_button("NEXT", 180.0, UITheme.ACCENT)
	_tutorial_next_button.pressed.connect(_next_tutorial_step)
	_bind_click(_tutorial_next_button)
	nav.add_child(_tutorial_next_button)

	_refresh_tutorial_step()

func _refresh_tutorial_step() -> void:
	var step_data: Dictionary = TUTORIAL_STEPS[_tutorial_step]
	_tutorial_step_badge.text = "STEP %d OF %d" % [_tutorial_step + 1, TUTORIAL_STEPS.size()]
	_tutorial_title_label.text = str(step_data["title"])
	_tutorial_summary_label.text = str(step_data["summary"])
	var lines: Array = step_data["bullets"]
	var bullet_text := ""
	for i in lines.size():
		if i > 0:
			bullet_text += "\n\n"
		bullet_text += "•  " + str(lines[i])
	_tutorial_bullets_label.text = bullet_text
	_tutorial_keys_label.text = str(step_data["keys"])

	for i in _tutorial_pips.size():
		if i == _tutorial_step:
			_tutorial_pips[i].color = UITheme.ACCENT
		elif i < _tutorial_step:
			_tutorial_pips[i].color = UITheme.TERTIARY
		else:
			_tutorial_pips[i].color = Color(UITheme.BORDER, 0.65)

	_tutorial_prev_button.disabled = _tutorial_step == 0
	var is_last := _tutorial_step == TUTORIAL_STEPS.size() - 1
	_tutorial_next_button.text = "PLAY CLASSIC" if is_last else "NEXT"
	_tutorial_time = 0.0
	if _tutorial_canvas != null:
		_tutorial_canvas.queue_redraw()

func _prev_tutorial_step() -> void:
	if _tutorial_step > 0:
		_tutorial_step -= 1
		_refresh_tutorial_step()

func _next_tutorial_step() -> void:
	if _tutorial_step < TUTORIAL_STEPS.size() - 1:
		_tutorial_step += 1
		_refresh_tutorial_step()
	else:
		_open_difficulty()

func _draw_tutorial_demo() -> void:
	var cols := 5
	var rows := 5
	var tile := 54.0
	var ox := (_tutorial_canvas.size.x - cols * tile) * 0.5
	var oy := (_tutorial_canvas.size.y - rows * tile) * 0.5
	var board_rect := Rect2(ox, oy, cols * tile, rows * tile)

	_tutorial_canvas.draw_rect(board_rect.grow(14.0), Color("#0b0a09"), true)
	_draw_mini_walls(_tutorial_canvas, ox, oy, cols, rows, tile, 14.0)
	_tutorial_canvas.draw_rect(board_rect.grow(2.0), Color(UITheme.TERTIARY, 0.6), false, 2.0)

	# Base grass layer
	for y in rows:
		for x in cols:
			var rect := Rect2(ox + x * tile + 1.0, oy + y * tile + 1.0, tile - 2.0, tile - 2.0)
			_draw_mini_grass(_tutorial_canvas, rect, x + _tutorial_step * 3, y)

	match _tutorial_step:
		0:
			_draw_demo_step_move(ox, oy, tile)
		1:
			_draw_demo_step_reveal(ox, oy, tile)
		2:
			_draw_demo_step_flag(ox, oy, tile)
		3:
			_draw_demo_step_fog_lives(ox, oy, tile)
		_:
			_draw_demo_step_win(ox, oy, tile)

func _draw_demo_step_move(ox: float, oy: float, tile: float) -> void:
	var cycle := fmod(_tutorial_time, 4.8)
	var p1_pos := Vector2(1.0, 2.0)
	var facing := Vector2i.RIGHT
	var badge := "TAP W · TURN ONLY"
	var badge_color := UITheme.TERTIARY

	if cycle < 1.2:
		facing = Vector2i.RIGHT
		badge = "READY · FACING RIGHT"
		badge_color = UITheme.MUTED
	elif cycle < 2.4:
		facing = Vector2i.UP
		badge = "TAP W · TURN UP"
	elif cycle < 3.5:
		facing = Vector2i.RIGHT
		var t := clampf((cycle - 2.4) / 0.55, 0.0, 1.0)
		p1_pos = Vector2(1.0, 2.0).lerp(Vector2(2.0, 2.0), t)
		badge = "HOLD D · STEP RIGHT"
		badge_color = UITheme.SUCCESS
	else:
		facing = Vector2i.RIGHT
		var t := clampf((cycle - 3.5) / 0.55, 0.0, 1.0)
		p1_pos = Vector2(2.0, 2.0).lerp(Vector2(3.0, 2.0), t)
		badge = "HOLD D · KEEP WALKING"
		badge_color = UITheme.SUCCESS

	var target := Vector2i(roundi(p1_pos.x), roundi(p1_pos.y)) + facing
	_draw_demo_target(ox, oy, tile, target, GameConfig.PLAYER_COLORS[0])
	_draw_demo_player(ox, oy, tile, p1_pos, facing, true)
	_draw_demo_badge(ox, oy, tile * 5.0, badge, badge_color)

func _draw_demo_step_reveal(ox: float, oy: float, tile: float) -> void:
	var cycle := fmod(_tutorial_time, 5.2)
	var revealed := cycle >= 1.2
	var highlight_ring := cycle >= 2.7
	var safe_open := [
		Vector2i(1, 2), Vector2i(2, 2), Vector2i(1, 3), Vector2i(2, 3),
		Vector2i(2, 1), Vector2i(3, 2), Vector2i(3, 3),
	]
	var nums := {
		Vector2i(2, 1): ["1", Color(0.44, 0.74, 1.0)],
		Vector2i(3, 2): ["1", Color(0.44, 0.74, 1.0)],
		Vector2i(2, 2): ["1", Color(0.44, 0.74, 1.0)],
	}
	if revealed:
		for cell in safe_open:
			var rect := Rect2(ox + cell.x * tile + 1.0, oy + cell.y * tile + 1.0, tile - 2.0, tile - 2.0)
			_draw_mini_stone(_tutorial_canvas, rect)
			if nums.has(cell):
				var nd: Array = nums[cell]
				_draw_mini_number(_tutorial_canvas, rect, str(nd[0]), nd[1], 24)
			else:
				_tutorial_canvas.draw_circle(rect.get_center(), 2.6, Color(0.32, 0.38, 0.44, 0.75))

	if highlight_ring:
		var pulse := sin(_tutorial_time * 6.0) * 0.5 + 0.5
		var ring_rect := Rect2(ox + 1.0 * tile, oy + 1.0 * tile, tile * 3.0, tile * 3.0)
		_tutorial_canvas.draw_rect(ring_rect, Color(UITheme.CYAN, 0.12 + pulse * 0.10), true)
		_tutorial_canvas.draw_rect(ring_rect, Color(UITheme.CYAN, 0.85), false, 2.2)
		var suspect := Rect2(ox + 3.0 * tile + 4.0, oy + 1.0 * tile + 4.0, tile - 8.0, tile - 8.0)
		_tutorial_canvas.draw_rect(suspect, Color(UITheme.DANGER, 0.25 + pulse * 0.25), true)
		_draw_mini_number(_tutorial_canvas, suspect, "?", UITheme.DANGER, 22)

	_draw_demo_target(ox, oy, tile, Vector2i(2, 2), GameConfig.PLAYER_COLORS[0])
	_draw_demo_player(ox, oy, tile, Vector2(1.0, 2.0), Vector2i.RIGHT, true)

	var badge := "PRESS Q · REVEAL AHEAD"
	var col := UITheme.TERTIARY
	if highlight_ring:
		badge = "NUMBER 1 = 1 MINE IN 8 NEIGHBORS"
		col = UITheme.CYAN
	elif revealed:
		badge = "0 TILE CASCADES SAFE ZONE"
		col = UITheme.SUCCESS
	_draw_demo_badge(ox, oy, tile * 5.0, badge, col)

func _draw_demo_step_flag(ox: float, oy: float, tile: float) -> void:
	var cycle := fmod(_tutorial_time, 5.0)
	var flagged := cycle >= 1.4
	var walking := cycle >= 2.8

	var safe_cells := [Vector2i(1, 2), Vector2i(2, 2), Vector2i(2, 1)]
	for cell in safe_cells:
		var rect := Rect2(ox + cell.x * tile + 1.0, oy + cell.y * tile + 1.0, tile - 2.0, tile - 2.0)
		_draw_mini_stone(_tutorial_canvas, rect)
	_draw_mini_number(
		_tutorial_canvas,
		Rect2(ox + 2.0 * tile + 1.0, oy + 1.0 * tile + 1.0, tile - 2.0, tile - 2.0),
		"1",
		Color(0.44, 0.74, 1.0),
		24
	)

	var p1_pos := Vector2(2.0, 1.0)
	if walking:
		var t := clampf((cycle - 2.8) / 0.65, 0.0, 1.0)
		p1_pos = Vector2(2.0, 1.0).lerp(Vector2(3.0, 1.0), t)

	if not walking:
		_draw_demo_target(ox, oy, tile, Vector2i(3, 1), GameConfig.PLAYER_COLORS[0])
	if flagged:
		_draw_mini_flag(_tutorial_canvas, Vector2(ox + 3.5 * tile, oy + 1.5 * tile), GameConfig.PLAYER_COLORS[0], _tutorial_time)

	_draw_demo_player(ox, oy, tile, p1_pos, Vector2i.RIGHT, true)

	var badge := "PRESS E · PLANT FLAG ON MINE"
	var col := UITheme.TERTIARY
	if walking:
		badge = "FLAGGED MINE · SAFE TO CROSS"
		col = UITheme.SUCCESS
	elif flagged:
		badge = "FLAG PLANTED (+1 IF REAL MINE)"
		col = GameConfig.PLAYER_COLORS[0]
	_draw_demo_badge(ox, oy, tile * 5.0, badge, col)

func _draw_demo_step_fog_lives(ox: float, oy: float, tile: float) -> void:
	var cycle := fmod(_tutorial_time, 5.2)
	var hit_mine := cycle >= 2.6

	var safe_rect := Rect2(ox + 1.0 * tile + 1.0, oy + 2.0 * tile + 1.0, tile - 2.0, tile - 2.0)
	_draw_mini_stone(_tutorial_canvas, safe_rect)
	_draw_mini_number(_tutorial_canvas, safe_rect, "1", Color(0.44, 0.74, 1.0), 24)

	var mine_rect := Rect2(ox + 3.0 * tile + 1.0, oy + 2.0 * tile + 1.0, tile - 2.0, tile - 2.0)
	if hit_mine:
		_tutorial_canvas.draw_texture_rect_region(STONE_TILESET, mine_rect, STONE_SAFE_SRC, Color(0.68, 0.28, 0.26))
		var mc := mine_rect.get_center()
		_tutorial_canvas.draw_circle(mc + Vector2(0.0, 2.0), 12.0, Color("#14181d"))
		_tutorial_canvas.draw_arc(mc + Vector2(0.0, 2.0), 12.0, 0.0, TAU, 24, UITheme.DANGER, 2.0)
		_tutorial_canvas.draw_circle(mc + Vector2(9.0, -13.0), 3.0, UITheme.TERTIARY)

	# Fog outside 3x3 vision centered on (2, 2)
	for y in 5:
		for x in 5:
			if absi(x - 2) <= 1 and absi(y - 2) <= 1:
				continue
			var fog_rect := Rect2(ox + x * tile, oy + y * tile, tile, tile)
			_tutorial_canvas.draw_rect(fog_rect, Color(0.02, 0.025, 0.03, 0.88), true)

	var vis_rect := Rect2(ox + 1.0 * tile, oy + 1.0 * tile, tile * 3.0, tile * 3.0)
	_tutorial_canvas.draw_rect(vis_rect, Color(UITheme.TERTIARY, 0.55), false, 2.0)

	_draw_demo_target(ox, oy, tile, Vector2i(3, 2), UITheme.DANGER if hit_mine else GameConfig.PLAYER_COLORS[0])
	_draw_demo_player(ox, oy, tile, Vector2(2.0, 2.0), Vector2i.RIGHT, true)

	var badge := "3x3 FOG VISION AROUND PLAYER"
	var col := UITheme.TERTIARY
	if hit_mine:
		badge = "UNFLAGGED MINE · -1 LIFE"
		col = UITheme.DANGER
	_draw_demo_badge(ox, oy, tile * 5.0, badge, col)

func _draw_demo_step_win(ox: float, oy: float, tile: float) -> void:
	var cycle := fmod(_tutorial_time, 4.8)
	var finished := cycle >= 2.4

	var open_cells := [Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)]
	for cell in open_cells:
		var rect := Rect2(ox + cell.x * tile + 1.0, oy + cell.y * tile + 1.0, tile - 2.0, tile - 2.0)
		_draw_mini_stone(_tutorial_canvas, rect)

	_draw_mini_flag(_tutorial_canvas, Vector2(ox + 1.5 * tile, oy + 1.5 * tile), GameConfig.PLAYER_COLORS[0], _tutorial_time)
	_draw_mini_flag(_tutorial_canvas, Vector2(ox + 2.5 * tile, oy + 1.5 * tile), GameConfig.PLAYER_COLORS[0], _tutorial_time + 0.6)
	_draw_mini_flag(_tutorial_canvas, Vector2(ox + 1.5 * tile, oy + 3.5 * tile), GameConfig.PLAYER_COLORS[0], _tutorial_time + 1.2)
	_draw_mini_flag(_tutorial_canvas, Vector2(ox + 3.5 * tile, oy + 1.5 * tile), GameConfig.PLAYER_COLORS[1], _tutorial_time + 1.8)
	_draw_mini_flag(_tutorial_canvas, Vector2(ox + 3.5 * tile, oy + 3.5 * tile), GameConfig.PLAYER_COLORS[1], _tutorial_time + 2.4)

	_draw_demo_player(ox, oy, tile, Vector2(1.0, 2.0), Vector2i.RIGHT, true)
	_draw_demo_player(ox, oy, tile, Vector2(3.0, 2.0), Vector2i.LEFT, false)

	var badge := "TIME 00:02 · RACE TO FLAG MINES"
	var col := UITheme.TERTIARY
	if finished:
		badge = "TIME UP · P1 3 vs P2 2 · P1 WINS"
		col = UITheme.SUCCESS
	_draw_demo_badge(ox, oy, tile * 5.0, badge, col)

func _draw_demo_target(ox: float, oy: float, tile: float, cell: Vector2i, col: Color) -> void:
	if cell.x < 0 or cell.y < 0 or cell.x >= 5 or cell.y >= 5:
		return
	var pulse := sin(_tutorial_time * 5.5) * 0.5 + 0.5
	var rect := Rect2(ox + cell.x * tile + 2.0, oy + cell.y * tile + 2.0, tile - 4.0, tile - 4.0).grow(-1.0 + pulse * 1.5)
	_tutorial_canvas.draw_rect(rect, Color(col, 0.14 + pulse * 0.12), true)
	_tutorial_canvas.draw_rect(rect, Color(col, 0.85), false, 2.4)

func _draw_demo_player(ox: float, oy: float, tile: float, cell_pos: Vector2, facing: Vector2i, is_p1: bool) -> void:
	var tex: Texture2D = P2_LEFT_TEX
	if is_p1:
		if facing == Vector2i.UP:
			tex = P1_UP_TEX
		elif facing == Vector2i.LEFT:
			tex = P1_LEFT_TEX
		elif facing == Vector2i.DOWN:
			tex = P1_DOWN_TEX
		else:
			tex = P1_RIGHT_TEX
	var cx := ox + (cell_pos.x + 0.5) * tile
	var cy := oy + (cell_pos.y + 0.5) * tile
	_tutorial_canvas.draw_circle(Vector2(cx, cy + 13.0), 12.0, Color(0.0, 0.0, 0.0, 0.35))
	_tutorial_canvas.draw_texture_rect(tex, Rect2(cx - 22.0, cy - 26.0, 44.0, 44.0), false)

func _draw_demo_badge(ox: float, oy: float, board_h: float, text: String, col: Color) -> void:
	var bar := Rect2(ox + 4.0, oy + board_h - 28.0, board_h - 8.0, 24.0)
	_tutorial_canvas.draw_rect(bar, Color(0.05, 0.04, 0.035, 0.90), true)
	_tutorial_canvas.draw_rect(bar, Color(col, 0.78), false, 1.5)
	var font := UITheme.get_body_font()
	var sz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
	var pos := Vector2(bar.get_center().x - sz.x * 0.5, bar.get_center().y + sz.y * 0.30)
	_tutorial_canvas.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)

func _draw_mini_walls(canvas: Control, ox: float, oy: float, cols: int, rows: int, tile: float, border: float) -> void:
	var wall_tint := Color(0.54, 0.50, 0.46)
	for x in cols:
		canvas.draw_texture_rect_region(WALL_TILESET, Rect2(ox + x * tile, oy - border, tile, border), WALL_CAP_SRC, wall_tint)
		canvas.draw_texture_rect_region(WALL_TILESET, Rect2(ox + x * tile, oy + rows * tile, tile, border), WALL_BODY_SRC, wall_tint.darkened(0.2))
	for y in rows:
		canvas.draw_texture_rect_region(WALL_TILESET, Rect2(ox - border, oy + y * tile, border, tile), WALL_BODY_SRC, wall_tint.darkened(0.2))
		canvas.draw_texture_rect_region(WALL_TILESET, Rect2(ox + cols * tile, oy + y * tile, border, tile), WALL_BODY_SRC, wall_tint.darkened(0.2))

func _draw_mini_grass(canvas: Control, rect: Rect2, x: int, y: int) -> void:
	var h_val: int = absi((x * 73856093) ^ (y * 19349663)) % 16
	var src := Rect2(float(h_val % 4) * 32.0, float(h_val / 4) * 32.0, 32.0, 32.0)
	canvas.draw_texture_rect_region(GRASS_TILESET, rect, src, Color(0.84, 0.88, 0.82))
	canvas.draw_rect(rect, Color(0.05, 0.08, 0.05, 0.35), false, 1.0)

func _draw_mini_stone(canvas: Control, rect: Rect2) -> void:
	canvas.draw_texture_rect_region(STONE_TILESET, rect, STONE_SAFE_SRC, Color(0.58, 0.60, 0.62))
	canvas.draw_rect(rect, Color(0.05, 0.06, 0.08, 0.45), false, 1.0)

func _draw_mini_number(canvas: Control, rect: Rect2, txt: String, col: Color, font_size: int) -> void:
	var font := UITheme.get_font()
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var pos := rect.get_center() + Vector2(-sz.x * 0.5, sz.y * 0.34)
	canvas.draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 3, Color(0.04, 0.04, 0.05, 0.95))
	canvas.draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)

func _draw_mini_flag(canvas: Control, center: Vector2, color: Color, t: float) -> void:
	var wave := sin(t * 5.0) * 1.6
	var pole_bottom := center + Vector2(8.0, 13.0)
	var pole_top := center + Vector2(8.0, -13.0)
	canvas.draw_circle(pole_bottom + Vector2(0.0, 1.5), 4.0, Color(0.0, 0.0, 0.0, 0.4))
	canvas.draw_line(pole_bottom, pole_top, Color(0.88, 0.84, 0.76), 2.2)
	var pennant := PackedVector2Array([
		pole_top,
		pole_top + Vector2(0.0, 11.0),
		pole_top + Vector2(-15.0, 5.5 + wave),
	])
	canvas.draw_colored_polygon(pennant, color)
	canvas.draw_polyline(
		PackedVector2Array([pennant[0], pennant[1], pennant[2], pennant[0]]),
		Color(0.05, 0.03, 0.02, 0.8),
		1.2
	)

func _build_manual_overlay() -> void:
	_manual_overlay = Control.new()
	_manual_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_manual_overlay.visible = false
	add_child(_manual_overlay)

	_manual_overlay.add_child(UITheme.make_overlay(Color(0.008, 0.008, 0.010, 0.88)))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_manual_overlay.add_child(center)

	var panel := UITheme.make_panel(Color(0.22, 0.18, 0.15, 0.98), UITheme.BORDER_BRIGHT)
	panel.custom_minimum_size = Vector2(820.0, 0.0)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	panel.add_child(layout)

	var title := UITheme.make_header("CONTROLS & RULES", 28, UITheme.TERTIARY)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	layout.add_child(UITheme.make_separator(UITheme.BORDER, 1.0))
	layout.add_child(UITheme.make_spacer(4.0))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	layout.add_child(columns)

	var p1_panel := _make_controls_panel(
		0,
		[
			["Turn / Move", "W A S D"],
			["Reveal Tile Ahead", "Q"],
			["Place / Remove Flag", "E"],
		]
	)
	columns.add_child(p1_panel)

	var p2_panel := _make_controls_panel(
		1,
		[
			["Turn / Move", "Arrow Keys"],
			["Reveal Tile Ahead", "."],
			["Place / Remove Flag", "/"],
		]
	)
	columns.add_child(p2_panel)

	layout.add_child(UITheme.make_spacer(6.0))
	var rules := UITheme.make_label(
		"•  Tap a direction to turn; hold to move. Interactions always target the tile ahead.\n"
		+ "•  Revealing or stepping on an unflagged mine costs 1 life; flagged mines are safe to cross.\n"
		+ "•  Blank tiles cascade open to numbered borders; flagged tiles block cascades.\n"
		+ "•  Vision is a 3x3 window. Safe numbers stay remembered; mine sightings fade outside view.\n"
		+ "•  At 0 lives, all your flags clear and you respawn after 3s with 1 reveal shield.\n"
		+ "•  Press Esc to pause. True scores reveal at 00:00, and most correct mine flags wins.",
		13,
		UITheme.MUTED
	)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(rules)

	layout.add_child(UITheme.make_spacer(6.0))
	var back_row := HBoxContainer.new()
	back_row.alignment = BoxContainer.ALIGNMENT_CENTER
	back_row.add_theme_constant_override("separation", 12)
	layout.add_child(back_row)

	var open_demo := UITheme.make_small_button("WATCH TUTORIAL", 190.0, UITheme.ACCENT)
	open_demo.pressed.connect(_open_tutorial)
	_bind_click(open_demo)
	back_row.add_child(open_demo)

	var back := UITheme.make_small_button("BACK", 150.0, UITheme.TERTIARY)
	back.pressed.connect(_close_overlays)
	_bind_click(back)
	back_row.add_child(back)
	_manual_back_button = back

func _make_controls_panel(player_id: int, rows: Array) -> PanelContainer:
	var panel := UITheme.make_panel(
		Color(0.20, 0.16, 0.14, 0.94),
		Color(GameConfig.PLAYER_COLORS[player_id], 0.45)
	)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)

	var title := UITheme.make_header(
		GameConfig.PLAYER_NAMES[player_id],
		17,
		GameConfig.PLAYER_COLORS[player_id]
	)
	layout.add_child(title)
	layout.add_child(UITheme.make_separator(Color(GameConfig.PLAYER_COLORS[player_id], 0.45), 1.0))

	for row in rows:
		var line := HBoxContainer.new()
		var action := UITheme.make_label(str(row[0]), 12, UITheme.MUTED)
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(action)
		var key := UITheme.make_label(str(row[1]), 12, UITheme.TEXT, true)
		line.add_child(key)
		layout.add_child(line)
	return panel

func _open_difficulty() -> void:
	_close_overlays()
	_set_menu_focus_enabled(false)
	_difficulty_overlay.visible = true
	if _difficulty_first_button != null:
		_difficulty_first_button.grab_focus()

func _open_tutorial() -> void:
	_close_overlays()
	_set_menu_focus_enabled(false)
	_tutorial_step = 0
	_refresh_tutorial_step()
	_tutorial_overlay.visible = true
	if _tutorial_next_button != null:
		_tutorial_next_button.grab_focus()

func _open_manual() -> void:
	_close_overlays()
	_set_menu_focus_enabled(false)
	_manual_overlay.visible = true
	if _manual_back_button != null:
		_manual_back_button.grab_focus()

func _close_overlays() -> void:
	if _difficulty_overlay != null:
		_difficulty_overlay.visible = false
	if _tutorial_overlay != null:
		_tutorial_overlay.visible = false
	if _manual_overlay != null:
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

func _input(event: InputEvent) -> void:
	if _tutorial_overlay != null and _tutorial_overlay.visible:
		if event.is_action_pressed("ui_right"):
			_play_click()
			_next_tutorial_step()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_left"):
			_play_click()
			_prev_tutorial_step()
			get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _any_overlay_open():
			_close_overlays()
			get_viewport().set_input_as_handled()
