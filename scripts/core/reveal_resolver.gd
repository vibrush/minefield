class_name RevealResolver
extends RefCounted

static func resolve(board: BoardModel, start_index: int) -> Array[int]:
	var revealed: Array[int] = []
	if board == null or start_index < 0 or start_index >= board.tile_count:
		return revealed
	if board.is_bomb(start_index) or board.has_flag(start_index):
		return revealed

	var visited := PackedByteArray()
	visited.resize(board.tile_count)
	visited.fill(0)
	var frontier: Array[int] = [start_index]
	var cursor := 0

	while cursor < frontier.size():
		var index: int = frontier[cursor]
		cursor += 1
		if visited[index] == 1:
			continue
		visited[index] = 1
		if board.is_bomb(index) or board.has_flag(index):
			continue

		revealed.append(index)
		if board.adjacent_bomb_count(index) != 0:
			continue

		for neighbor in board.neighbor_indices(index):
			if visited[neighbor] == 1:
				continue
			if board.is_bomb(neighbor) or board.has_flag(neighbor):
				continue
			frontier.append(neighbor)

	return revealed
