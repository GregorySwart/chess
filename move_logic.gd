class_name Moves


static func get_moves(
	piece: Piece,
	last_move_piece: Piece,
	last_move_origin: String,
	last_move_destination: String,
	board_dict: Dictionary[String, Piece],
) -> Array[Move]:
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
) -> Array[Move]:
	var potential_moves: Array[Move] = []
	var current_square: Vector2i = Utils.alg_to_board_coords(piece.get_square_alg(board_dict))
	var origin_alg: String = piece.get_square_alg(board_dict)
	var offset: int

	if piece.get_rank_num(board_dict) in [8, 1]:
		return potential_moves

	# One step
	if piece.get_rank_num(board_dict) < 8 and piece.get_rank_num(board_dict) > 1:
		offset = 1 if piece.colour == Consts.Colour.WHITE else -1
		var target_alg: String = Utils.board_coords_to_alg(Vector2i(current_square.x, current_square.y + offset))
		if target_alg not in board_dict:
			var potential_move: Move = Move.new()
			potential_move.origin = origin_alg
			potential_move.destination = target_alg

			potential_moves.append(potential_move)
	
	# Two steps - only if the pawn has not yet moved
	if not piece.has_moved:
		offset = 2 if piece.colour == Consts.Colour.WHITE else -2
		var target_alg: String = Utils.board_coords_to_alg(Vector2i(current_square.x, current_square.y + offset))
		if target_alg not in board_dict:
			var potential_move: Move = Move.new()
			potential_move.origin = origin_alg
			potential_move.destination = target_alg

			potential_moves.append(potential_move)
	
	# Captures
	if piece.get_file_num(board_dict) > 1:
		offset = 1 if piece.colour == Consts.Colour.WHITE else -1
		var target_board_coords: Vector2i = Vector2i(current_square.x - 1, current_square.y + offset)
		var target_alg: String = Utils.board_coords_to_alg(target_board_coords)
		if target_alg in board_dict:
			var target_piece: Piece = board_dict[target_alg]
			if target_piece.colour != piece.colour:
				var potential_move: Move = Move.new()
				potential_move.origin = origin_alg
				potential_move.destination = target_alg
				potential_move.capture = target_piece

				potential_moves.append(potential_move)
	
	if piece.get_file_num(board_dict) < 8:
		offset = 1 if piece.colour == Consts.Colour.WHITE else -1
		var target_board_coords: Vector2i = Vector2i(current_square.x + 1, current_square.y + offset)
		var target_alg: String = Utils.board_coords_to_alg(target_board_coords)
		if target_alg in board_dict:
			var target_piece: Piece = board_dict[target_alg]
			if target_piece.colour != piece.colour:
				var potential_move: Move = Move.new()
				potential_move.origin = origin_alg
				potential_move.destination = target_alg
				potential_move.capture = target_piece

				potential_moves.append(potential_move)

	# TODO En passant
	print("[get_pawn_moves] - returning %s" % str(potential_moves.map(func(x: Move) -> String: return x.destination)))
	return potential_moves


static func get_knight_moves(
	_piece: Piece,
	_board_dict: Dictionary[String, Piece],
) -> Array[Move]:
	return []


static func get_bishop_moves(
	_piece: Piece,
	_board_dict: Dictionary[String, Piece],
) -> Array[Move]:
	return []


static func get_rook_moves(
	_piece: Piece,
	_board_dict: Dictionary[String, Piece],
) -> Array[Move]:
	return []


static func get_queen_moves(
	_piece: Piece,
	_board_dict: Dictionary[String, Piece],
) -> Array[Move]:
	return []


static func get_king_moves(
	_piece: Piece,
	_last_move_piece: Piece,
	_last_move_origin: String,
	_last_move_destination: String,
	_board_dict: Dictionary[String, Piece],
) -> Array[Move]:
	return []


static func handle_move(piece: Piece, move_obj: Move) -> void:
	if not move_obj.capture:
		move_piece(piece, move_obj)
		return

	capture_piece(piece, move_obj)
	return


static func move_piece(piece: Piece, move_obj: Move) -> void:
	# Standard move - the given piece moves

	piece.position = Utils.alg_to_pixel_coords(move_obj.destination)
	piece.has_moved = true

	Board.board_dict.erase(move_obj.origin)
	Board.board_dict[move_obj.destination] = piece

	Board.last_move_piece = piece
	Board.last_move_origin = move_obj.origin
	Board.last_move_destination = move_obj.destination

	Board.turn = Utils.update_turn(Board.turn)
	Board.move_sound.play()


static func capture_piece(attacker: Piece, move_obj: Move) -> void:
	# Standard capture - the attacker occupies the defender's square and the defender is removed from the board

	var defender: Piece = move_obj.capture
	var attacker_square: String = attacker.get_square_alg(Board.board_dict)
	var defender_square: String = defender.get_square_alg(Board.board_dict)

	print(move_obj.destination)
	print(Utils.alg_to_pixel_coords(move_obj.destination))
	print(defender.get_square_alg(Board.board_dict))
	defender.queue_free()
	
	attacker.position = Utils.alg_to_pixel_coords(move_obj.destination)
	attacker.has_moved = true

	Board.board_dict.erase(attacker_square)
	Board.board_dict.erase(defender_square)
	Board.board_dict[defender_square] = attacker

	Board.last_move_piece = attacker
	Board.last_move_origin = attacker_square
	Board.last_move_destination = defender_square

	Board.turn = Utils.update_turn(Board.turn)
	Board.deselect_piece()

	Board.capture_sound.play()

	print(attacker.get_square_alg(Board.board_dict))
