extends CharacterBody2D
class_name Player

const SPEED = 100.0
var idle_anim: String = "idle_front"

# Variável estática para armazenar a posição do jogador, acessível por outras classes
static var this_position:Vector2

func _physics_process(_delta: float) -> void:
	# Gerencia o movimento do jogador com base na entrada do teclado
	var move_direction = Vector2(int(Input.is_action_pressed("right"))-int(Input.is_action_pressed("left")), 
	int(Input.is_action_pressed("down")) - int(Input.is_action_pressed("up")))
	velocity = move_direction.normalized() * SPEED
	move_and_slide()
	this_position = position # Atualiza a posição do jogador para que outras classes possam acessá-la
	if move_direction != Vector2.ZERO:
		if move_direction.y > 0:
			$sprite.flip_h = false
			$sprite.play("walk_front") 
			idle_anim = "idle_front"
		elif move_direction.y < 0:
			$sprite.flip_h = false
			$sprite.play("walk_back")
			idle_anim = "idle_back"
		elif move_direction.x > 0:
			$sprite.flip_h = false
			$sprite.play("walk_side")
			idle_anim = "idle_side"
		elif move_direction.x < 0:
			$sprite.flip_h = true
			$sprite.play("walk_side")
			idle_anim = "idle_side"
	else: 
		$sprite.play(idle_anim)
