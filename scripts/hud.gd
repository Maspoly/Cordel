extends CanvasLayer

class_name HUD

static var selected_cordel:int = 1

func _process(_delta: float) -> void:
	selected_cordel = clamp(selected_cordel, 0, 3) # impede que o valor de selected_cordel ultrapasse os limites definidos (0 a 3)
	print("Selected cordel: ", selected_cordel)

	match selected_cordel:
		1:
			$"select".position = $red.position
		2:
			$"select".position = $blue.position
		3:
			$"select".position = $green.position

	if selected_cordel < 3:
		if Input.is_action_just_pressed("rol_up"):
			selected_cordel += 1
	if selected_cordel > 0:
		if Input.is_action_just_pressed("rol_down"):
			selected_cordel -= 1
