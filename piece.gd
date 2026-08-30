extends RigidBody2D
class_name Piece

@export var type: Consts.PieceType
@export var colour: Consts.Colour
@export var has_moved: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$"Selection Box".hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not self == Board.selected_piece:
		$"Selection Box".hide()
	else:
		$"Selection Box".show()


func get_square_alg() -> String:
	# Get the algebraic representation of the square the piece occupies (e.g. "a4)
	return Board.board_dict.find_key(self)


func get_square_board_coords() -> Vector2i:
	# Get the board coordinates of the square the piece occupies (e.g. "a4" -> (1, 4))
	var _square_alg: String
	_square_alg = Board.board_dict.find_key(self)

	var square_board_coords: Vector2i
	square_board_coords = Utils.alg_to_board_coords(_square_alg)
	return square_board_coords


func get_rank_num() -> int:
	# Get the rank of the current piece in an integer representation

	var square_board_coords: Vector2i
	square_board_coords = get_square_board_coords()

	return square_board_coords.y


func get_file_num() -> int:
	# Get the rank of the current piece in an integer representation - A -> 1, B -> 2 etc.
	
	var square_board_coords: Vector2i
	square_board_coords = get_square_board_coords()

	return square_board_coords.x
