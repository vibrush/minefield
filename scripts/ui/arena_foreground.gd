extends Node2D

const PLAYER_SPRITES := [
	{
		Vector2i.DOWN: preload("res://assets/sprites/mafia/Red_Idle_Front_Down.png"),
		Vector2i.UP: preload("res://assets/sprites/mafia/Red_Idle_Back_Up.png"),
		Vector2i.LEFT: preload("res://assets/sprites/mafia/Red_Idle_Left.png"),
		Vector2i.RIGHT: preload("res://assets/sprites/mafia/Red_Idle_Right.png"),
	},
	{
		Vector2i.DOWN: preload("res://assets/sprites/mafia/Blue_Idle_Front_Down.png"),
		Vector2i.UP: preload("res://assets/sprites/mafia/Blue_Idle_Back_Up.png"),
		Vector2i.LEFT: preload("res://assets/sprites/mafia/Blue_Idle_Left.png"),
		Vector2i.RIGHT: preload("res://assets/sprites/mafia/Blue_Idle_Right.png"),
	},
]

var arena_view
var _pulse_time := 0.0
var _visual_cells: Array[Vector2] = []

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	_pulse_time += delta
	if arena_view != null and arena_view.board != null:
		_update_visual_positions(delta)
		queue_redraw()

func _update_visual_positions(delta: float) -> void:
	var count: int = arena_view.players.size()
	if _visual_cells.size() != count:
		_visual_cells.clear()
		for player in arena_view.players:
			_visual_cells.append(Vector2(player.cell))
		return
	var blend := 1.0 - exp(-18.0 * delta)
	for i in count:
		var target := Vector2(arena_view.players[i].cell)
		# Snap immediately on respawn or large jump; lerp smoothly across adjacent grid steps
		if _visual_cells[i].distance_to(target) > 2.2:
			_visual_cells[i] = target
		else:
			_visual_cells[i] = _visual_cells[i].lerp(target, blend)

func _draw() -> void:
	if arena_view == null or arena_view.board == null:
		return
	_draw_target_highlight()
	_draw_flags()
	_draw_players()

func _draw_target_highlight() -> void:
	var view_id: int = arena_view.player_id
	var player: PlayerState = arena_view.players[view_id]
	if not player.is_active_for_actions():
		return

	var target: Vector2i = player.target_cell()
	if not arena_view.board.in_bounds(target):
		var center := _cell_center(player.cell) + Vector2(player.facing) * (GameConfig.TILE_SIZE * 0.5)
		var tip := center + Vector2(player.facing) * -8.0
		draw_line(center, tip, Color(UITheme.DANGER, 0.55), 2.0)
		return

	var rect := _cell_rect(target)
	var color: Color = player.color
	var index: int = arena_view.board.index_of(target)
	if arena_view.board.has_flag(index) and arena_view.board.flag_owner(index) != view_id:
		color = UITheme.DANGER

	var pulse := sin(_pulse_time * 5.0) * 0.5 + 0.5
	var pulsed_rect := rect.grow(-2.0 + pulse * 1.5)
	draw_rect(pulsed_rect, Color(color, 0.08 + pulse * 0.12), true)
	draw_rect(pulsed_rect, Color(color, 0.65 + pulse * 0.35), false, 2.0 + pulse * 1.0)
	var bracket := 9.0
	var corner_color := Color(color, 0.75 + pulse * 0.25)
	var b_rect := rect.grow(pulse * 1.5)
	draw_line(b_rect.position + Vector2(0, bracket), b_rect.position, corner_color, 3.0)
	draw_line(b_rect.position, b_rect.position + Vector2(bracket, 0), corner_color, 3.0)
	draw_line(Vector2(b_rect.end.x, b_rect.position.y + bracket), Vector2(b_rect.end.x, b_rect.position.y), corner_color, 3.0)
	draw_line(Vector2(b_rect.end.x, b_rect.position.y), Vector2(b_rect.end.x - bracket, b_rect.position.y), corner_color, 3.0)
	draw_line(Vector2(b_rect.position.x, b_rect.end.y - bracket), Vector2(b_rect.position.x, b_rect.end.y), corner_color, 3.0)
	draw_line(Vector2(b_rect.position.x, b_rect.end.y), Vector2(b_rect.position.x + bracket, b_rect.end.y), corner_color, 3.0)
	draw_line(Vector2(b_rect.end.x, b_rect.end.y - bracket), b_rect.end, corner_color, 3.0)
	draw_line(b_rect.end, Vector2(b_rect.end.x - bracket, b_rect.end.y), corner_color, 3.0)

func _draw_flags() -> void:
	var view_id: int = arena_view.player_id
	for index in arena_view.board.tile_count:
		var owner_id: int = arena_view.board.flag_owner(index)
		if owner_id == GameConfig.FLAG_OWNER_NONE:
			continue
		var visible: bool = arena_view.fog.is_visible(view_id, index)
		if owner_id != view_id and not visible:
			continue
		var center := _cell_center(arena_view.board.cell_of(index))
		var alpha := 1.0 if visible else 0.55
		var color: Color = arena_view.players[owner_id].color
		var wave := sin(_pulse_time * 5.2 + float(index) * 0.7) * 1.8
		var pole_bottom := center + Vector2(9.0, 15.0)
		var pole_top := center + Vector2(9.0, -15.0)
		draw_circle(pole_bottom + Vector2(0.0, 1.5), 4.5, Color(0.0, 0.0, 0.0, 0.42 * alpha))
		draw_line(pole_bottom, pole_top, Color(0.86, 0.82, 0.74, alpha), 2.5)
		var pennant := PackedVector2Array([
			pole_top,
			pole_top + Vector2(0.0, 12.0),
			pole_top + Vector2(-17.0, 6.0 + wave),
		])
		draw_colored_polygon(pennant, Color(color, alpha))
		draw_polyline(
			PackedVector2Array([pennant[0], pennant[1], pennant[2], pennant[0]]),
			Color(0.06, 0.04, 0.03, 0.78 * alpha),
			1.2
		)
		draw_circle(pole_bottom, 2.8, Color(0.20, 0.16, 0.14, alpha))

func _draw_players() -> void:
	var view_id: int = arena_view.player_id
	for player in arena_view.players:
		if player.is_eliminated:
			continue
		if player.id != view_id and not arena_view.fog.is_visible(view_id, arena_view.board.index_of(player.cell)):
			continue
		_draw_player(player, player.id == view_id)

func _draw_player(player: PlayerState, is_self: bool) -> void:
	var visual_cell := _visual_cells[player.id] if player.id < _visual_cells.size() else Vector2(player.cell)
	var center := visual_cell * GameConfig.TILE_SIZE + Vector2.ONE * (GameConfig.TILE_SIZE * 0.5)
	var alpha := 1.0 if is_self else 0.90
	var char_pulse := sin(_pulse_time * 4.2 + float(player.id) * 1.2) * 0.5 + 0.5
	var shadow := Color(0.0, 0.0, 0.0, 0.34 + char_pulse * 0.08)
	draw_circle(center + Vector2(0.0, 14.0), 13.5 + char_pulse * 1.2, shadow)

	var sprite_set: Dictionary = PLAYER_SPRITES[player.id % PLAYER_SPRITES.size()]
	var texture: Texture2D = sprite_set.get(player.facing, sprite_set[Vector2i.DOWN])
	var base_size := 48.0
	var sprite_w := base_size + char_pulse * 2.5
	var sprite_h := base_size - char_pulse * 1.5
	var foot_y := center.y + base_size * 0.44
	var dest_rect := Rect2(
		Vector2(center.x - sprite_w * 0.5, foot_y - sprite_h),
		Vector2(sprite_w, sprite_h)
	)
	var modulate_color := Color(1.0, 1.0, 1.0, alpha)
	if player.respawn_protection > 0:
		var shield_pulse := sin(_pulse_time * 8.0) * 0.5 + 0.5
		modulate_color = Color(1.0, 1.0, 1.0, alpha).lerp(Color(UITheme.CYAN, alpha), 0.25 + shield_pulse * 0.35)
	draw_texture_rect(texture, dest_rect, false, modulate_color)

	var font := UITheme.get_body_font()
	var text := "P" + str(player.id + 1)
	var size := 11
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	var draw_pos := center + Vector2(-text_size.x * 0.5, -24.0 - char_pulse * 1.5)
	draw_string_outline(font, draw_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, Color(0.0, 0.0, 0.0, 0.9 * alpha))
	draw_string(font, draw_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(player.color, alpha))

func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell) * GameConfig.TILE_SIZE + Vector2.ONE * (GameConfig.TILE_SIZE * 0.5)

func _cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(cell) * GameConfig.TILE_SIZE, Vector2.ONE * GameConfig.TILE_SIZE)
