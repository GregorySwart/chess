class_name Moves


static func get_moves(
	piece: Piece,
	last_move_piece: Piece,
	last_move_origin: String,
	last_move_destination: String,
	board_dict: Dictionary[String, Piece],
) -> Array[String]:
	if piece.type == Consts.PieceType.PAWN:
		return get_pawn_moves(
			piece,
			board_dict,
		)
	if piece.type == Consts.PieceType.KNIGHT:
		return get_knight_moves(
			piece,
			board_dict,
		)
	if piece.type == Consts.PieceType.BISHOP:
		return get_bishop_moves(
			piece,
			board_dict,
		)
	if piece.type == Consts.PieceType.ROOK:
		return get_rook_moves(
			piece,
			board_dict,
		)
	if piece.type == Consts.PieceType.QUEEN:
		return get_queen_moves(
			piece,
			board_dict,
		)
	if piece.type == Consts.PieceType.KING:
		return get_king_moves(
			piece,
			last_move_piece,
			last_move_origin,
			last_move_destination,
			board_dict,
		)
	
	push_error("Unhandled move logic in get_moves() - returning empty Array!")
	return Array()


static func get_pawn_moves(
	piece: Piece,
	board_dict: Dictionary[String, Piece],
) -> Array[String]:
	var potential_moves: Array[String] = []
	var current_square: Vector2i = Utils.alg_to_board_coords(piece.get_square_alg(board_dict))
	var offset: int

	# One step
	if piece.get_rank_num(board_dict) < 8:
		offset = 1 if piece.colour == Consts.Colour.WHITE else -1
		var target_alg: String = Utils.board_coords_to_alg(Vector2i(current_square.x, current_square.y + offset))
		if target_alg not in board_dict:
			potential_moves.append(target_alg)
	
	# Two steps - only if the pawn has not yet moved
	if not piece.has_moved:
		offset = 2 if piece.colour == Consts.Colour.WHITE else -2
		var target_alg: String = Utils.board_coords_to_alg(Vector2i(current_square.x, current_square.y + offset))
		if target_alg not in board_dict:
			potential_moves.append(target_alg)
	
	# Captures
	if piece.get_file_num(board_dict) > 1:
		offset = 1 if piece.colour == Consts.Colour.WHITE else -1
		var target_board_coords: Vector2i = Vector2i(current_square.x - 1, current_square.y + offset)
		var target_alg: String = Utils.board_coords_to_alg(target_board_coords)
		if target_alg in board_dict:
			var target_piece: Piece = board_dict[target_alg]
			if target_piece.colour != piece.colour:
				potential_moves.append(target_alg)
	
	if piece.get_file_num(board_dict) < 8:
		offset = 1 if piece.colour == Consts.Colour.WHITE else -1
		var target_board_coords: Vector2i = Vector2i(current_square.x + 1, current_square.y + offset)
		var target_alg: String = Utils.board_coords_to_alg(target_board_coords)
		if target_alg in board_dict:
			var target_piece: Piece = board_dict[target_alg]
			if target_piece.colour != piece.colour:
				potential_moves.append(target_alg)

	# TODO En passant
	print("[get_pawn_moves] - returning %s" % str(potential_moves))
	return potential_moves

static func get_knight_moves(
	piece: Piece,
	board_dict: Dictionary[String, Piece],
) -> Array[String]:
	return []

static func get_bishop_moves(
	piece: Piece,
	board_dict: Dictionary[String, Piece],
) -> Array[String]:
	return []

static func get_rook_moves(
	piece: Piece,
	board_dict: Dictionary[String, Piece],
) -> Array[String]:
	return []

static func get_queen_moves(
	piece: Piece,
	board_dict: Dictionary[String, Piece],
) -> Array[String]:
	return []

static func get_king_moves(
	piece: Piece,
	last_move_piece: Piece,
	last_move_origin: String,
	last_move_destination: String,
	board_dict: Dictionary[String, Piece],
) -> Array[String]:
	return []


static func move(piece: Piece):
	# Standard move
	pass


static func capture(attacker: Piece, defender: Piece, board_dict: Dictionary[String, Piece]) -> void:
	# Standard capture - the attacker occupies the defender's square and the defender is removed from the board
	var attacker_square: String = attacker.get_square_alg(board_dict)
	var defender_square: String = defender.get_square_alg(board_dict)

	attacker.position = defender.position
	attacker.square_alg = defender_square

	Board.board_dict.erase(defender_square)
	Board.board_dict[defender_square] = attacker

	Board.last_move_piece = attacker
	Board.last_move_origin = attacker_square
	Board.last_move_destination = defender_square

	Board.turn = Utils.update_turn(Board.turn)
	Board.deselect_piece(attacker)
	defender.queue_free()

	# $"Piece Captured".play() # TODO Figure out how to play music here


static func capture_en_passant(attacker: Piece, defender: Piece):
	# En passant capture - the attacker occupies a square other than that of the defender andthe defender is removed
	pass
