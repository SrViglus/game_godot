extends CharacterBody2D

const SPEED = 100.0
var current_dir = "front"

func _ready():
	$AnimatedSprite2D.play("front_idle")

func _physics_process(_delta):
	# 1. Obter movimento nos eixos (Retorna 0 se teclas opostas forem pressionadas)
	var x_axis = Input.get_axis("move_left", "move_right")
	var y_axis = Input.get_axis("move_up", "move_down")
	
	var input_dir = Vector2(x_axis, y_axis)
	
	# Normalizamos para que a velocidade diagonal não seja mais rápida que a reta
	if input_dir.length() > 1:
		input_dir = input_dir.normalized()

	# 2. Atualizar a direção atual baseada no input
	if input_dir != Vector2.ZERO:
		update_current_direction(x_axis, y_axis)
		velocity = input_dir * SPEED
		play_anim(1)
	else:
		velocity = Vector2.ZERO
		play_anim(0)

	move_and_slide()

# Função para decidir qual string de direção usar
func update_current_direction(x, y):
	if x != 0 and y != 0: # Diagonais
		if y > 0:
			current_dir = "diagonal_front_right" if x > 0 else "diagonal_front_left"
		else:
			current_dir = "diagonal_back_right" if x > 0 else "diagonal_back_left"
	elif x != 0: # Laterais puras
		current_dir = "right" if x > 0 else "left"
	elif y != 0: # Verticais puras
		current_dir = "down" if y > 0 else "up"

func play_anim(movement):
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
