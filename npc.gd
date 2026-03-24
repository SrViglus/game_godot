extends CharacterBody2D

@export var player_node: CharacterBody2D
@export var stop_distance: float = 20.0 # Distância mínima para parar
const SPEED = 100.0

var position_history: Array = []
var current_dir = "front"

func _physics_process(_delta):
	if player_node:
		# 1. Calcular a distância real entre o NPC e o Player
		var distance_to_player = global_position.distance_to(player_node.global_position)
		
		# 2. Registrar a posição do player para criar o rastro
		position_history.append(player_node.global_position)
		
		# 3. Lógica de Movimento:
		# Só se move se estiver MAIS LONGE que a stop_distance
		if distance_to_player > stop_distance:
			if position_history.size() > 5: # Pequeno buffer para suavizar
				var target_pos = position_history.pop_front()
				var direction = global_position.direction_to(target_pos)
				
				velocity = direction * SPEED
				update_current_direction(direction.x, direction.y)
				play_anim(1) # Caminhando
				move_and_slide()
		else:
			# Se estiver perto o suficiente, ele limpa o histórico antigo 
			# para não "tentar" andar depois que você parou
			if position_history.size() > 0:
				position_history.clear()
			
			velocity = Vector2.ZERO
			play_anim(0) # Idle

func update_current_direction(x, y):
	# (Mantém a mesma lógica de direção do código anterior)
	if abs(x) > 0.5 and abs(y) > 0.5:
		if y > 0:
			current_dir = "diagonal_front_right" if x > 0 else "diagonal_front_left"
		else:
			current_dir = "diagonal_back_right" if x > 0 else "diagonal_back_left"
	elif abs(x) > abs(y):
		current_dir = "right" if x > 0 else "left"
	else:
		current_dir = "down" if y > 0 else "up"

func play_anim(movement):
	# (Mantém a mesma lógica de animação match/flip_h do código anterior)
	var anim = $AnimatedSprite2D
	match current_dir:
		"right", "left":
			anim.flip_h = (current_dir == "left")
			anim.play("side_walk" if movement == 1 else "side_idle")
		"down":
			anim.flip_h = false
			anim.play("front_walk" if movement == 1 else "front_idle")
		"up":
			anim.flip_h = false
			anim.play("back_walk" if movement == 1 else "back_idle")
		"diagonal_front_right", "diagonal_front_left":
			anim.flip_h = (current_dir == "diagonal_front_left")
			anim.play("diagonal_front_walk" if movement == 1 else "diagonal_front_idle")
		"diagonal_back_right", "diagonal_back_left":
			anim.flip_h = (current_dir == "diagonal_back_left")
			anim.play("diagonal_back_walk" if movement == 1 else "diagonal_back_idle")
