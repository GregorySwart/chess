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

static var selected_piece: Piece

static var capture_sound: AudioStreamPlayer
static var move_sound: AudioStreamPlayer

var current_potential_moves: Array[Move]
var move_indicators: Array[MoveIndicator] = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	turn = Consts.Colour.WHITE
	capture_sound = get_node("Piece Captured")
	move_sound = get_node("Piece Moved")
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


func select_piece(piece: Piece) -> void:
	selected_piece = piece


static func deselect_piece() -> void:
	selected_piece = null


func get_current_turn_piece_squares() -> Array[String]:
	var squares: Array[String] = []

	for square in board_dict:
		var piece: Piece = board_dict[square]
		if piece.colour == turn:
			squares.append(square)

	return squares


func get_potential_move_squares() -> Array[String]:
	var squares: Array[String] = []

	for move in current_potential_moves:
		squares.append(move.destination)
	
	return squares


func update_current_potential_moves(piece: Piece) -> void:
	remove_move_indicators()

	if not piece:
		current_potential_moves = []
		return

	current_potential_moves = Moves.get_moves(
		piece,
		last_move_piece,
		last_move_origin,
		last_move_destination,
	)

	render_move_indicators()


func find_clicked_move(clicked_square: String) -> Move:
	for current_potential_move in current_potential_moves:
		if clicked_square == current_potential_move.destination:
			return current_potential_move
	
	print("No current potential move found for clicked square %s" % clicked_square)
	return null


func render_move_indicators() -> void:
	var current_potential_moves_squares: Array[String] = []
	for current_potential_move in current_potential_moves:
		current_potential_moves_squares.append(current_potential_move.destination)

	print(
		"Rendering %s move indicators at: %s" % [
			len(current_potential_moves_squares), str(current_potential_moves_squares)
		])

	for square in current_potential_moves_squares:
		var move_indicator: Node = move_indicator_scene.instantiate()
		move_indicator.position = Utils.alg_to_pixel_coords(square)
		move_indicator.square_alg = square
		add_child(move_indicator)
		move_indicators.append(move_indicator)


func remove_move_indicators() -> void:
	print("Removing all move indicators...")
	for move_indicator in move_indicators:
		move_indicator.queue_free()
	move_indicators = []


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
	# deselect_piece(attacker)
	defender.queue_free()
	$"Piece Captured".play()


func handle_left_click(event: InputEvent) -> void:
	remove_move_indicators()

	var clicked_square: String = Utils.pixel_coords_to_alg(event.position)
	print("Clicked %s" % clicked_square)
	
	var potential_move_squares: Array[String] = get_potential_move_squares()
	var current_turn_piece_squares: Array[String] = get_current_turn_piece_squares()

	if not selected_piece:
		# Click on own piece -> Select the piece and update potential moves
		print("%s square pieces: %s" % [Consts.Colour.keys()[turn], current_turn_piece_squares])
		if clicked_square in current_turn_piece_squares:
			var clicked_piece: Piece = fetch_piece_at_square(clicked_square)
			select_piece(clicked_piece)

			update_current_potential_moves(clicked_piece)
			print(
				"Current potential moves: %s" % \
				str(current_potential_moves.map(func(x: Move) -> String: return x.destination))
			)
			return


		# Click on opponent piece -> Nothing happens
		# Click on empty square -> Nothing happens
		return
	
	if selected_piece:
		if clicked_square in potential_move_squares:
			# Click on square in current_potential_moves -> handle move
			# 1. Find move object clicked on in current_potential_moves
			var move_to_execute: Move = find_clicked_move(clicked_square)

			# 2. Execute move
			print("Moving to %s..." % clicked_square)
			Moves.handle_move(selected_piece, move_to_execute)
			deselect_piece()
			return
		
		# Click on currently selected own piece -> Deselect it
		var selected_piece_square: String = selected_piece.get_square_alg()
		if clicked_square == selected_piece_square:
			deselect_piece()
			return
		
		# Click on own piece -> Select the piece and update potential moves
		if clicked_square in current_turn_piece_squares:
			var clicked_piece: Piece = fetch_piece_at_square(clicked_square)
			select_piece(clicked_piece)

			update_current_potential_moves(clicked_piece)
			print(
				"Current potential moves: %s" % \
				str(current_potential_moves.map(func(x: Move) -> String: return x.destination))
			)
			return

		# Click on square not in current_potential_moves -> handle deselect
		deselect_piece()
		update_current_potential_moves(null)
		return


func _on_board_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("left_click"):
		handle_left_click(event)

	return

# TODO Refactor castling logic and deprecate the below - create bespoke fn or add to move_utils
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
