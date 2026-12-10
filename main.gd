extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$HUD.start_game.connect(start_game)
	
	$Board.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func start_game() -> void:
	print("Starting the game! (From MAIN)")
	$Board.show()
	$Board.board_setup()
	$Board._ready()
