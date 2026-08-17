extends TileMapLayer

class_name Board

const WHITE_PAWN_SQUARES = ["a2", "b2", "c2", "d2", "e2", "f2", "g2", "h2"]
const BLACK_PAWN_SQUARES = ["a7", "b7", "c7", "d7", "e7", "f7", "g7", "h7"]
const WHITE_KNIGHT_SQUARES = ["b1", "g1"]
const BLACK_KNIGHT_SQUARES = ["b8", "g8"]
const WHITE_BISHOP_SQUARES = ["c1", "f1"]
const BLACK_BISHOP_SQUARES = ["c8", "f8"]
const WHITE_ROOK_SQUARES = ["a1", "h1"]
const BLACK_ROOK_SQUARES = ["a8", "h8"]
const WHITE_QUEEN_SQUARES = ["d1"]
const BLACK_QUEEN_SQUARES = ["d8"]
const WHITE_KING_SQUARES = ["e1"]
const BLACK_KING_SQUARES = ["e8"]

@export var move_indicator_scene: PackedScene
@export var white_pawn_scene: PackedScene
@export var black_pawn_scene: PackedScene
@export var white_knight_scene: PackedScene
@export var black_knight_scene: PackedScene
@export var white_bishop_scene: PackedScene
@export var black_bishop_scene: PackedScene
@export var white_rook_scene: PackedScene
@export var black_rook_scene: PackedScene
@export var white_queen_scene: PackedScene
@export var black_queen_scene: PackedScene
@export var white_king_scene: PackedScene
@export var black_king_scene: PackedScene

# TODO Refactor selected piece tracking logic
# - Piece.square_alg and the board_dict key both represent the same data - enforce one single selected piece globally
# - Keep one dedicated selected piece as an attribute of the board

# Keep track of all pieces in a dict to ensure only one piece sits on a square
static var board_dict: Dictionary[String, Piece] = {}
static var turn: Consts.Colour  # Whose turn is it?
static var last_move_piece: Piece
static var last_move_origin: String
static var last_move_destination: String
var move_indicators: Array[MoveIndicator] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	turn = Consts.Colour.WHITE
	board_setup()

# TODO Factor board_setup out into a config
func board_setup() -> void:
	## Place all pieces on the board for the initial position

	for square: String in WHITE_PAWN_SQUARES:
		Utils.spawn_piece(self, white_pawn_scene, square, board_dict)

	for square: String in BLACK_PAWN_SQUARES:
		Utils.spawn_piece(self, black_pawn_scene, square, board_dict)

	for square: String in WHITE_KNIGHT_SQUARES:
		Utils.spawn_piece(self, white_knight_scene, square, board_dict)

	for square: String in BLACK_KNIGHT_SQUARES:
		Utils.spawn_piece(self, black_knight_scene, square, board_dict)
	
	for square: String in WHITE_BISHOP_SQUARES:
		Utils.spawn_piece(self, white_bishop_scene, square, board_dict)

	for square: String in BLACK_BISHOP_SQUARES:
		Utils.spawn_piece(self, black_bishop_scene, square, board_dict)

	for square: String in WHITE_ROOK_SQUARES:
		Utils.spawn_piece(self, white_rook_scene, square, board_dict)

	for square: String in BLACK_ROOK_SQUARES:
		Utils.spawn_piece(self, black_rook_scene, square, board_dict)

	for square: String in WHITE_QUEEN_SQUARES:
		Utils.spawn_piece(self, white_queen_scene, square, board_dict)

	for square: String in BLACK_QUEEN_SQUARES:
		Utils.spawn_piece(self, black_queen_scene, square, board_dict)

	for square: String in WHITE_KING_SQUARES:
		Utils.spawn_piece(self, white_king_scene, square, board_dict)

	for square: String in BLACK_KING_SQUARES:
		Utils.spawn_piece(self, black_king_scene, square, board_dict)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Some print statements for debugging
	if Input.is_action_pressed("s"):
		var currently_selected_piece: Piece = get_selected_piece()
		if currently_selected_piece:
			print("Selected piece: %s (%s)" % [currently_selected_piece.type, currently_selected_piece])
			print("Piece.square_alg: %s" % currently_selected_piece.square_alg)
			print("Piece.position: %s" % currently_selected_piece.position)
			var potential_moves: Array[String]
			potential_moves = currently_selected_piece.get_moves(
				board_dict, last_move_piece, last_move_origin, last_move_destination)
			print("Potential moves: %s" % str(potential_moves))
			
		else:
			print("No piece selected")
		print("Number of pieces on board: %s" % str(len(board_dict)))
		
		print("Board dictionary:")
		for k in board_dict:
			var v: Piece = board_dict[k]
			print("%s: %s (%s)" % [k , v.type, v])
	
	if Input.is_action_pressed("m"):
		var currently_selected_piece: Piece = get_selected_piece()
		if currently_selected_piece:
			var potential_moves: Array[String]
			potential_moves = currently_selected_piece.get_moves(
				board_dict, last_move_piece, last_move_origin, last_move_destination)
			print("Potential moves: %s" % str(potential_moves))
			
	if Input.is_action_pressed("b"):
		print("Total pieces in board_dict: %d" % len(board_dict))
		for k: String in board_dict.keys():
			var v: Piece = board_dict[k]
			if is_instance_valid(v):
				print("%s: %s" % [k, str(v.type)])
			else:
				print("Found invalid instance at %s!" % k)

func fetch_piece_at_square(alg: String) -> Piece:
	print("Fetching piece at %s..." % alg)
	var piece: Piece = board_dict.get(alg)

	return piece

func get_selected_piece() -> Piece:
	## Return the currently selected piece - if no piece is selected, return null
	print("Checking for any selected pieces...")
	for square in board_dict:
		var piece: Piece = board_dict[square]
		if piece.is_selected:
			print("Found selected piece %s at %s" % [piece, square])
			return piece
	
	print("No selected pieces found on the board - checked %s" % str(board_dict.keys()))
	return null

func remove_move_indicators() -> void:
	print("Removing all move indicators...")
	for move_indicator in move_indicators:
		print("Removing move indicator at %s" % move_indicator.square_alg)
		move_indicator.queue_free()
	move_indicators = []

func select_piece(piece: Piece) -> void:
	piece.is_selected = true

static func deselect_piece(piece: Piece) -> void:
	if piece:
		piece.is_selected = false

# TODO Refactor castling logic
# Add checks for the following:
# - whether rook exists at expected square
# - whether the rook has moved
# - whether squares between king and rook are empty
func check_castling(piece: Piece, destination_alg: String) -> void:
	if piece.type == Consts.PieceType.KING and piece.colour == Consts.Colour.WHITE and destination_alg == "g1":
		var rook: Piece = board_dict["h1"]
		rook.position = Utils.alg_to_pixel_coords("f1")
		rook.square_alg = "f1"
		rook.has_moved = true
		board_dict.erase("h1")
		board_dict["f1"] = rook
	elif piece.type == Consts.PieceType.KING and piece.colour == Consts.Colour.WHITE and destination_alg == "c1":
		var rook: Piece = board_dict["a1"]
		rook.position = Utils.alg_to_pixel_coords("d1")
		rook.square_alg = "d1"
		rook.has_moved = true
		board_dict.erase("a1")
		board_dict["d1"] = rook
	elif piece.type == Consts.PieceType.KING and piece.colour == Consts.Colour.BLACK and destination_alg == "g8":
		var rook: Piece = board_dict["h8"]
		rook.position = Utils.alg_to_pixel_coords("f8")
		rook.square_alg = "f8"
		rook.has_moved = true
		board_dict.erase("h8")
		board_dict["f8"] = rook
	elif piece.type == Consts.PieceType.KING and piece.colour == Consts.Colour.BLACK and destination_alg == "c8":
		var rook: Piece = board_dict["a8"]
		rook.position = Utils.alg_to_pixel_coords("d8")
		rook.square_alg = "d8"
		rook.has_moved = true
		board_dict.erase("a8")
		board_dict["d8"] = rook


func move_piece(piece: Piece, destination_alg: String) -> void:
	var start_position: String = piece.square_alg
	piece.position = Utils.alg_to_pixel_coords(destination_alg)
	piece.square_alg = destination_alg
	piece.has_moved = true
	board_dict.erase(start_position)
	board_dict[destination_alg] = piece
	last_move_piece = piece
	last_move_origin = start_position
	last_move_destination = destination_alg

	check_castling(piece, destination_alg)

	turn = Utils.update_turn(turn)
	$"Piece Moved".play()

func capture_piece(attacker: Piece, defender: Piece) -> void:
	var start_position: String = attacker.square_alg
	var destination_alg: String = defender.square_alg
	attacker.position = defender.position
	attacker.square_alg = destination_alg
	board_dict.erase(start_position)
	board_dict[destination_alg] = attacker
	last_move_piece = attacker
	last_move_origin = start_position
	last_move_destination = destination_alg

	turn = Utils.update_turn(turn)
	deselect_piece(attacker)
	defender.queue_free()
	$"Piece Captured".play()

# TODO Refactor en passant logic - let the pawn move generator return en passant targets and handle capture in a helper
func capture_en_passant(attacker: Piece, defender: Piece, destination_alg: String) -> void:
	var start_position: String = attacker.square_alg
	attacker.position = Utils.alg_to_pixel_coords(destination_alg)
	attacker.square_alg = destination_alg
	board_dict.erase(start_position)
	board_dict[destination_alg] = attacker
	last_move_piece = attacker
	last_move_origin = start_position
	last_move_destination = destination_alg

	turn = Utils.update_turn(turn)
	deselect_piece(attacker)
	board_dict.erase(defender.square_alg)
	defender.queue_free()
	$"Piece Captured".play()


# TODO Refactor this mess
# Create helper methods:
# - handle_empty_square_click()
# - handle_piece_click()
# - handle_enemy_capture()
# - handle_en_passant()
func _on_board_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	## Board is clicked
	if event.is_action_pressed("left_click"):
		remove_move_indicators()
		
		var alg: String = Utils.pixel_coords_to_alg(event.position)  # Clicked square (algebraic notation)
		print("Clicked board at %s which is identified as %s" % [event.position, alg])
		var previously_selected_piece: Piece = get_selected_piece()
		var clicked_piece: Piece = fetch_piece_at_square(alg)
		
		var previously_selected_piece_pos: String = previously_selected_piece.square_alg \
			if previously_selected_piece else "<NONE>"
		var clicked_piece_pos: String = clicked_piece.square_alg if clicked_piece else "<NONE>"
		print("Previously selected piece: %s - clicked piece: %s" % [previously_selected_piece_pos, clicked_piece_pos])
		
		# TODO Tidy up these elifs
		if not clicked_piece and not previously_selected_piece:
			# Nothing happens - maybe add some logging
			pass
		
		elif not clicked_piece and previously_selected_piece:
			# A piece is already selected and the user clicks on an empty square -> Move or deselect or en passant
			
			var potential_moves: Array[String]
			if previously_selected_piece.type == Consts.PieceType.PAWN:
				potential_moves = Moves.get_moves(
					previously_selected_piece,
					last_move_piece,
					last_move_origin,
					last_move_destination,
					board_dict,
				)
			else:
				potential_moves = previously_selected_piece.get_moves(
					board_dict, last_move_piece, last_move_origin, last_move_destination)
			
			
			if alg in potential_moves:
				# Check en passant conditions:

				if last_move_piece:

					# 1. Last move was made by a piece of an opposing colour to the previously selected piece
					var ep_opp_colour: bool = previously_selected_piece.colour != last_move_piece.colour

					# 1. Last move was a double move
					var last_move_origin_rank: int = Utils.alg_to_board_coords(last_move_origin)[1]
					var last_move_dest_rank: int = Utils.alg_to_board_coords(last_move_destination)[1]
					var ep_double_move: bool = abs(last_move_origin_rank - last_move_dest_rank) == 2

					# 2. The previously selected piece is a pawn
					var ep_last_moved_pawn: bool = (
						last_move_piece.type in [Consts.PieceType.PAWN, Consts.PieceType.PAWN]
					)

					# 3. The previously selected piece is on the same rank as the piece that made the last move
					var last_move_piece_rank: int = Utils.alg_to_board_coords(last_move_piece.square_alg)[1]
					var selected_piece_rank: int = Utils.alg_to_board_coords(previously_selected_piece.square_alg)[1]
					var ep_same_rank: bool = last_move_piece_rank == selected_piece_rank

					# 4. The previously selected piece is on the a file adjacent to the piece that made the last move
					var last_move_piece_file: int = Utils.alg_to_board_coords(last_move_piece.square_alg)[0]
					var selected_piece_file: int = Utils.alg_to_board_coords(previously_selected_piece.square_alg)[0]
					var ep_adjacent_file: bool = abs(last_move_piece_file - selected_piece_file) == 1

					if ep_opp_colour and ep_last_moved_pawn and ep_same_rank and ep_adjacent_file and ep_double_move:
						capture_en_passant(previously_selected_piece, last_move_piece, alg)
					else:
						move_piece(previously_selected_piece, alg)
				else:
					move_piece(previously_selected_piece, alg)

			deselect_piece(previously_selected_piece)
		
		elif clicked_piece and not previously_selected_piece:
			# There is no piece already selected and the user clicks on a piece -> Select the piece
			
			if clicked_piece.colour != turn:
				return
			
			select_piece(clicked_piece)
			
			var potential_moves: Array[String]
			if clicked_piece.type == Consts.PieceType.PAWN:
				potential_moves = Moves.get_moves(
					clicked_piece,
					last_move_piece,
					last_move_origin,
					last_move_destination,
					board_dict,
				)
			else:
				potential_moves = clicked_piece.get_moves(
					board_dict, last_move_piece, last_move_origin, last_move_destination)
			
			for potential_move in potential_moves:
				print(
					"Rendering move indicator at %s %s" %
					[potential_move, str(Utils.alg_to_pixel_coords(potential_move))]
				)
				var move_indicator: Node = move_indicator_scene.instantiate()
				move_indicator.position = Utils.alg_to_pixel_coords(potential_move)
				move_indicator.square_alg = potential_move
				add_child(move_indicator)
				move_indicators.append(move_indicator)
		
		elif clicked_piece and previously_selected_piece:
			# A piece is already selected and the user clicks on another piece -> Cap or deselect
			
			if clicked_piece == previously_selected_piece:
				deselect_piece(previously_selected_piece)
				return
			
			if clicked_piece.colour == turn:
				deselect_piece(previously_selected_piece)
				select_piece(clicked_piece)

				var potential_moves: Array[String]
				if clicked_piece.type == Consts.PieceType.PAWN:
					potential_moves = Moves.get_moves(
						clicked_piece,
						last_move_piece,
						last_move_origin,
						last_move_destination,
						board_dict,
					)
				else:
					potential_moves = clicked_piece.get_moves(
						board_dict, last_move_piece, last_move_origin, last_move_destination)

				for potential_move in potential_moves:
					print(
						"Rendering move indicator at %s %s" %
						[potential_move, str(Utils.alg_to_pixel_coords(potential_move))]
					)
					var move_indicator: Node = move_indicator_scene.instantiate()
					move_indicator.position = Utils.alg_to_pixel_coords(potential_move)
					move_indicator.square_alg = potential_move
					add_child(move_indicator)
					move_indicators.append(move_indicator)
				return
			
			if clicked_piece.colour != turn:
				var potential_moves: Array[String]
				potential_moves = previously_selected_piece.get_moves(
					board_dict, last_move_piece, last_move_origin, last_move_destination)
				for potential_move in potential_moves:
					print(
						"Rendering move indicator at %s %s" %
						[potential_move, str(Utils.alg_to_pixel_coords(potential_move))]
					)
					var move_indicator: Node = move_indicator_scene.instantiate()
					move_indicator.position = Utils.alg_to_pixel_coords(potential_move)
					move_indicator.square_alg = potential_move
					add_child(move_indicator)
					move_indicators.append(move_indicator)

				if clicked_piece.square_alg in potential_moves:
					capture_piece(previously_selected_piece, clicked_piece)
					remove_move_indicators()
					
				else:
					deselect_piece(previously_selected_piece)
					deselect_piece(clicked_piece)
					remove_move_indicators()
		
		else:
			print("UNHANDLED CLICK!!!")


static func update_last_move_piece(piece: Piece) -> void:
	last_move_piece = piece
