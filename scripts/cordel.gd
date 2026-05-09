extends Node2D
class_name Cordel
@onready var cordel_shape = $cordel_shape
@onready var outline = $outline

var monted:bool = false
var is_there:bool = false
var color:Color = Color.WHITE_SMOKE
var used_abillity:bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if global_position.y > Player.this_position.y - 6:
		if outline != null:
			$outline.z_index = 1
		if cordel_shape != null:
			$cordel_shape.z_index = 1
	else:
		if outline != null:
			$outline.z_index = -1
		if cordel_shape != null:
			$cordel_shape.z_index = -1

	if is_there:
		# Verifica se o cordel já foi montado, se não, permite escolher a cor e montar o cordel
		if !monted:
			if HUD.selected_cordel == 1:
				outline.default_color = Color.RED
			elif HUD.selected_cordel == 2:
				outline.default_color = Color.BLUE
			elif HUD.selected_cordel == 3:
				outline.default_color = Color.GREEN
			# Permite montar o cordel quando a ação for realizada, usando os pontos do outline para criar o polígono do cordel
			if Input.is_action_just_pressed("action"):
				var A = outline.get_point_position(0)
				var B = outline.get_point_position(1)
				var C = outline.get_point_position(2)
				var D = outline.get_point_position(3)
				print("criando poligono")
				cordel_shape.color = outline.default_color
				cordel_shape.polygon = PackedVector2Array([A, B, C, D])
				monted = true # impede que o cordel seja montado novamente, mantendo a cor e forma escolhida
				color = outline.default_color
				outline.width = 2 # esconde o outline para mostrar apenas o cordel montado
		else:
			# Permite mostrar a mensagem de poder massa acontecendo quando a ação for realizada, usando a cor do cordel para a mensagem
			outline.default_color = Color.BLACK
			if Input.is_action_just_pressed("action"):
				if !used_abillity:
					used_abillity = true # impede que a habilidade seja usada novamente, mantendo o efeito visual e a mensagem
					show_message("*PODER MASSA ACONTECENDO*")


func show_message(text: String):
	# Cria um label para mostrar a mensagem, define o texto e a cor com base na cor do cordel, e posiciona acima do objeto
	var label = Label.new()
	get_tree().current_scene.add_child(label)
	# Define a cor do texto com base na cor do cordel
	label.text = text
	label.add_theme_font_size_override("font_size", 3)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 1)

	label.global_position = global_position + Vector2(-10, -20)
	
	# Aguarda um tempo para a mensagem desaparecer e depois remove o label e o cordel da cena
	await get_tree().create_timer(1.5).timeout
	label.queue_free()
	queue_free()


func _on_contact_area_body_entered(body: Node2D) -> void:
	if body is Player:
		is_there = true


func _on_contact_area_body_exited(body: Node2D) -> void:
	if body is Player:
		is_there = false
		outline.default_color = Color.WHITE_SMOKE
