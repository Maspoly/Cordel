extends Sprite2D

# Esta classe é tipo a Line2D, mas com adição minhas
class MyRope extends Line2D:
	var pinned:bool = false # indica se ela já foi pinada
	var origin:Sprite2D # armazena o objeto de origem da corda 
	var destiny:Sprite2D # armazena o objeto de destino da corda 
	var square: Array = []
	var shadow: Line2D = Line2D.new() # linha para criar a sombra da corda, dando um efeito visual de profundidade


static var ropes:Array = [] # atributo estático que tem todos as cordas da cena
static var total_ropes:int = 0 # numero total de cordas da cena
static var roped:bool = false # verifica se o jogador está com corda ligada a ele
var is_there:bool = false
var this_rope:int = -1 # corda *desse* objeto, -1 indica que ainda não tem corda

func _process(_delta: float) -> void:
	_line_management()

# Gerencia a criação, atualização e remoção das cordas conectadas ao jogador e aos objetos
func _line_management() -> void:
	if Input.is_action_just_pressed("action"):
		if roped and ropes[this_rope] != null and ropes[this_rope].origin == self:
			print("Removendo corda em ", self.name)
			ropes[this_rope].queue_free() # remove a corda da cena
			ropes[this_rope].shadow.queue_free() # remove a sombra da corda da cena
			roped = false # permite criar novas cordas
			ropes.remove_at(this_rope) # remove a corda da lista de cordas
			this_rope = -1 # reseta a corda do objeto para criar novas cordas
			print("corda removida, total_ropes: ", total_ropes)
			print("corda removida, this_rope: ", this_rope)
			total_ropes -= 1 # decrementa o total de cordas para manter o controle correto do índice das cordas
			if this_rope >= total_ropes:
				this_rope = -1 # reseta a corda do objeto se o índice da corda for maior ou igual ao total de cordas restantes
			print("corda removida, total_ropes: ", self.name, this_rope, total_ropes)

	# Atualiza a posição do ponto final da corda para seguir o jogador
	if this_rope != -1:
		# Verifica se a corda existe e se não está pinada antes de atualizar a posição do ponto final
		if ropes[this_rope] != null and ropes[this_rope].pinned == false:
			var player_local = ropes[this_rope].to_local(Player.this_position)
			ropes[this_rope].set_point_position(1, player_local)
			#atualiza a posição do ponto final da sombra da corda para seguir o jogador, dando um efeito visual de profundidade
			var start_local = ropes[this_rope].shadow.to_local(ropes[this_rope].get_point_position(0))
			ropes[this_rope].shadow.set_point_position(0, start_local + Vector2(0, 5))
			var end_local = ropes[this_rope].shadow.to_local(ropes[this_rope].get_point_position(1))
			ropes[this_rope].shadow.set_point_position(1, end_local + Vector2(0, 5))

	# Verifica se o jogador está na área do objeto e se a ação de pinagem da corda foi realizada
	if is_there:
		# -1 indica que a corda ainda não foi criada para *este* objeto
		if this_rope == -1: 
			if !roped: # Verifica se já existe uma corda criada para outro objeto, impedindo criar múltiplas cordas para o jogador
				if Input.is_action_just_pressed("action"):
					print("Criando corda para ", self.name)
					total_ropes += 1
					this_rope = total_ropes - 1

					# Cria uma nova corda e adiciona à cena e à lista de cordas
					ropes.append(MyRope.new())
					get_tree().current_scene.add_child(ropes[this_rope])
					ropes[this_rope].width = 1
					ropes[this_rope].default_color = Color.NAVAJO_WHITE
					# cria um ponto local para a posição e adciona os pontos inicial e final da corda
					var start = ropes[this_rope].to_local(global_position)
					var end = ropes[this_rope].to_local(Player.this_position)
					ropes[this_rope].add_point(start)
					ropes[this_rope].add_point(end)
					ropes[this_rope].z_index = 0 # define a z_index para garantir que a corda fique atrás do jogador
					ropes[this_rope].origin = self # armazena o objeto de origem na corda para referência futura
					roped = true # impede que outras cordas sejam criadas para outros objetos enquanto esta corda não for pinada
					ropes[this_rope].shadow.width = 1
					ropes[this_rope].shadow.default_color = Color(0,0,0,0.5)
					ropes[this_rope].shadow.z_index = -2 # define a z_index para garantir que a sombra da corda fique atrás da corda e do jogador
					get_tree().current_scene.add_child(ropes[this_rope].shadow) # adiciona a sombra
					ropes[this_rope].shadow.add_point(ropes[this_rope].get_point_position(1))
					ropes[this_rope].shadow.add_point(ropes[this_rope].get_point_position(0))


func _square_management() -> void:
	var rope = ropes[this_rope]

	var cordel_num:int 

	var size = rope.get_point_position(1) - rope.get_point_position(0)
	print("tamanho da corda: ", size.length())
	if size.length() < 50.0:
		return # impede criar o quadrado se a corda for muito curta, evitando problemas de colisão e visual
	elif size.length() < 120.0:
		cordel_num = 1 # corda curta
	elif size.length() < 200.0:
		cordel_num = 2 # corda média
	else:
		cordel_num = 3 # corda longa

	# calcula os pontos A e B da corda para criar o quadrado de referência para a corda
	var A = rope.to_global(rope.get_point_position(0))
	var B = rope.to_global(rope.get_point_position(1))


	for i in range(cordel_num):

		# calcula o ponto médio da corda para posicionar o quadrado
		var t = (i + 1.0) / (cordel_num + 1.0) # t é um valor entre 0 e 1 que representa a posição relativa ao longo da corda
		# Aqui ele encontra o ponto na corda onde o quadrado deve ser posicionado
		var mid = A + (B - A) * t

		# calcula a direção da corda para orientar o quadrado corretamente
		var dir = (B - A).normalized()
		var half_width = 5.0 # Usamos metate pois o quadrdo é desenhado a partir do centro
		var height = 10.0
		# calula os pontos A, B, C e D do quadrado com base na direção da corda e nas dimensões definidas
		var A2 = mid - dir * half_width
		var B2 = mid + dir * half_width
		var C = B2 + Vector2(0, height)
		var D = A2 + Vector2(0, height)
		# Cria uma instância do cordel, adiciona à cena e posiciona no centro do quadrado
		var cordel_scene = preload("res://scenes/cordel.tscn")
		var cordel = cordel_scene.instantiate()
		get_tree().current_scene.add_child(cordel)
		# Posiciona o cordel no centro do quadrado para garantir que ele fique alinhado corretamente
		var center = (A2 + B2 + C + D) * 0.25
		cordel.position = center
		# Montamos o quadrado do cordel usando os pontos calculados
		cordel.outline.default_color = Color.WHITE_SMOKE
		cordel.outline.width = 1
		cordel.outline.add_point(cordel.to_local(A2))
		cordel.outline.add_point(cordel.to_local(B2))
		cordel.outline.add_point(cordel.to_local(C))
		cordel.outline.add_point(cordel.to_local(D))
		cordel.outline.add_point(cordel.to_local(A2))
		# Armazena o quadrado do cordel na lista de quadrados da corda para referência futura
		rope.square.append(cordel)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if is_there == false:
		if body is Player:
			is_there = true
			# Verifica se o jogador já tem uma corda por pinar e se a corda mais recente não é originada por este objeto
			if roped and total_ropes > 0:
				if ropes[total_ropes - 1] != null and ropes[total_ropes - 1].origin != self:
					# Verfica se a corda atual já existe no mesmo sentido ou no sentido contrário
					var have_ropes = false
					for rope in ropes:
						# Se já existir, nada acontece, se não existir, a corda é pinada
						if rope != null and ((rope.destiny == ropes[total_ropes - 1].origin and rope.origin == self) or (rope.destiny == self and rope.origin == ropes[total_ropes - 1].origin)):
							have_ropes = true

					if !have_ropes:
						# pina a corda no objeto destino
						ropes[total_ropes - 1].destiny = self
						ropes[total_ropes - 1].set_point_position(1, self.position)
						ropes[total_ropes - 1].pinned = true
						var end_local = ropes[this_rope].shadow.to_local(ropes[this_rope].get_point_position(1))
						ropes[this_rope].shadow.set_point_position(1, end_local + Vector2(0, 5))
						# reseta a corda do objeto de origem para criar novas cordas
						roped = false
						ropes[total_ropes - 1].origin.this_rope = -1
						call_deferred("_square_management")
						print(ropes[this_rope].square)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is Player:
		is_there = false
