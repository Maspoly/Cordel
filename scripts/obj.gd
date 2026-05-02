extends Sprite2D

var is_there:bool = false
var line:Line2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if line != null:
		line.set_point_position(1, get_global_mouse_position())
	if is_there:
		if Input.is_action_just_pressed("action"):
			line = Line2D.new()
			add_child(line)
			line.add_point(global_position)
			line.add_point($"../Player".global_position)
	



func _on_tree_entered() -> void:
	pass # Replace with function body.

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		is_there = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is Player:
		is_there = false
