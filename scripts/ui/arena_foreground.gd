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
	var color := UITheme.ACCENT
	var index: int = arena_view.board.index_of(target)
	if arena_view.board.has_flag(index):
		color = UITheme.DANGER if arena_view.board.flag_owner(index) != view_id else UITheme.ACCENT
	elif arena_view.exploration.is_safe_known(view_id, index):
		color = UITheme.CYAN

	draw_rect(rect.grow(-2.0), Color(color, 0.10), true)
	draw_rect(rect.grow(-2.0), Color(color, 0.92), false, 2.5)
	var bracket := 9.0
	var corner_color := Color(color, 1.0)
	draw_line(rect.position + Vector2(0, bracket), rect.position, corner_color, 3.0)
	draw_line(rect.position, rect.position + Vector2(bracket, 0), corner_color, 3.0)
	draw_line(Vector2(rect.end.x, rect.position.y + bracket), Vector2(rect.end.x, rect.position.y), corner_color, 3.0)
	draw_line(Vector2(rect.end.x, rect.position.y), Vector2(rect.end.x - bracket, rect.position.y), corner_color, 3.0)
	draw_line(Vector2(rect.position.x, rect.end.y - bracket), Vector2(rect.position.x, rect.end.y), corner_color, 3.0)
	draw_line(Vector2(rect.position.x, rect.end.y), Vector2(rect.position.x + bracket, rect.end.y), corner_color, 3.0)
	draw_line(Vector2(rect.end.x, rect.end.y - bracket), rect.end, corner_color, 3.0)
	draw_line(rect.end, Vector2(rect.end.x - bracket, rect.end.y), corner_color, 3.0)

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
		var pole_bottom := center + Vector2(9.0, 15.0)
		var pole_top := center + Vector2(9.0, -14.0)
		draw_line(pole_bottom, pole_top, Color(0.78, 0.83, 0.87, alpha), 2.0)
		var pennant := PackedVector2Array([
			pole_top,
			pole_top + Vector2(0.0, 11.0),
			pole_top + Vector2(-15.0, 5.5),
		])
		draw_colored_polygon(pennant, Color(color, alpha))
		draw_circle(pole_bottom, 3.0, Color(0.16, 0.18, 0.2, alpha))

func _draw_players() -> void:
	var view_id: int = arena_view.player_id
	for player in arena_view.players:
		if player.is_eliminated:
			continue
		if player.id != view_id and not arena_view.fog.is_visible(view_id, arena_view.board.index_of(player.cell)):
			continue
		_draw_player(player, player.id == view_id)

func _draw_player(player: PlayerState, is_self: bool) -> void:
	var center := _cell_center(player.cell)
	var alpha := 1.0 if is_self else 0.90
	var shadow := Color(0.0, 0.0, 0.0, 0.38)
	draw_circle(center + Vector2(0.0, 14.0), 14.0, shadow)

	var sprite_set: Dictionary = PLAYER_SPRITES[player.id % PLAYER_SPRITES.size()]
	var texture: Texture2D = sprite_set.get(player.facing, sprite_set[Vector2i.DOWN])
	var sprite_size := 48.0
	var dest_rect := Rect2(
		center - Vector2(sprite_size * 0.5, sprite_size * 0.56),
		Vector2(sprite_size, sprite_size)
	)
	draw_texture_rect(texture, dest_rect, false, Color(1.0, 1.0, 1.0, alpha))

	if is_self:
		draw_arc(center + Vector2(0.0, 12.0), 19.0, 0.0, TAU, 32, Color(player.color, 0.72), 1.5)
	if player.respawn_protection > 0:
		draw_arc(center, 25.0, 0.0, TAU, 36, Color(UITheme.CYAN, 0.85), 2.0)
		draw_arc(center, 28.0, 0.0, TAU, 36, Color(UITheme.CYAN, 0.25), 1.0)

	var font := ThemeDB.fallback_font
	var text := "P" + str(player.id + 1)
	var size := 11
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	var draw_pos := center + Vector2(-text_size.x * 0.5, -24.0)
	draw_string_outline(font, draw_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, Color(0.0, 0.0, 0.0, 0.9 * alpha))
	draw_string(font, draw_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(player.color, alpha))

func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell) * GameConfig.TILE_SIZE + Vector2.ONE * (GameConfig.TILE_SIZE * 0.5)

func _cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(cell) * GameConfig.TILE_SIZE, Vector2.ONE * GameConfig.TILE_SIZE)
