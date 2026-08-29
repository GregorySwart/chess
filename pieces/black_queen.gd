extends Piece
class_name BlackQueen


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	type = Consts.PieceType.QUEEN
	colour = Consts.Colour.BLACK


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super(delta)
