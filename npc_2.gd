extends CharacterBody2D

# --- CONFIGURAÇÕES DO PLAYER ---
@export var player_path: NodePath
@onready var player = get_node_or_null(player_path)

# --- REFERÊNCIAS DOS SPRITES DO NPC ---
@onready var sprite = $AnimatedSprite2D 
@onready var pointer = $AnimatedSprite2D2 

# --- REFERÊNCIAS DA INTERFACE ---
@onready var dialogo_ui = $DialogoUI
@onready var fala_label = $DialogoUI/FundoEscuro/Panel/Fala
@onready var aviso_label = $DialogoUI/FundoEscuro/Panel/AvisoEnter

# --- VARIÁVEIS DE CONTROLE ---
var detection_radius: float = 60.0
var esta_no_dialogo: bool = false
var velocidade_texto: float = 0.05 
var tween: Tween 

func _ready():
	if sprite:
		sprite.modulate = Color(1, 1, 1, 1) 
	if dialogo_ui:
		dialogo_ui.hide()
	if pointer:
		pointer.hide()

func _process(_delta):
	if not player: return

	# 1. LÓGICA DURANTE O DIÁLOGO
	if esta_no_dialogo:
		# Durante o diálogo, APENAS o Enter (ui_accept) funciona para pular/fechar
		if Input.is_action_just_pressed("ui_accept"):
			_gerenciar_clique_dialogo()
		return 

	# 2. LÓGICA FORA DO DIÁLOGO
	var distance = global_position.distance_to(player.global_position)
	
	if distance <= detection_radius:
		if pointer:
			pointer.show()
			pointer.play("pointer")
		
		look_at_player()
		
		# PARA INICIAR: Agora APENAS a tecla F funciona
		if Input.is_key_pressed(KEY_F):
			iniciar_dialogo()
	else:
		if pointer: 
			pointer.hide()
			pointer.stop()
		sprite.play("front_idle")
		sprite.flip_h = false 

func iniciar_dialogo():
	esta_no_dialogo = true
	if dialogo_ui:
		dialogo_ui.show()
	if pointer: 
		pointer.hide()
	
	if fala_label:
		fala_label.text = "Ola! Sou um NPC de testes..."
		fala_label.visible_ratio = 0.0 
		
		if aviso_label:
			aviso_label.hide()
		
		# Limpa tween anterior se existir para evitar bugs
		if tween:
			tween.kill()
			
		tween = get_tree().create_tween()
		var tempo_total = fala_label.text.length() * velocidade_texto
		tween.tween_property(fala_label, "visible_ratio", 1.0, tempo_total)
		tween.finished.connect(_on_tween_finished)
	
	if player:
		player.set_physics_process(false)
		player.set_process(false)

func _gerenciar_clique_dialogo():
	# Se o texto ainda está sendo escrito (Tween rodando)
	if tween and tween.is_running():
		tween.kill() 
		fala_label.visible_ratio = 1.0 
		_on_tween_finished() 
	else:
		# Se o texto já terminou, fecha o diálogo
		encerrar_dialogo()

func _on_tween_finished():
	if aviso_label:
		aviso_label.show()

func encerrar_dialogo():
	esta_no_dialogo = false
	if dialogo_ui:
		dialogo_ui.hide()
	
	if player:
		player.set_physics_process(true)
		player.set_process(true)

func look_at_player():
	var diff = player.global_position - global_position
	var angle = rad_to_deg(diff.angle())
	sprite.flip_h = false

	# Lógica das 8 direções
	if angle > -22.5 and angle <= 22.5: sprite.play("side_idle")
	elif angle > 22.5 and angle <= 67.5: sprite.play("diagonal_front_idle")
	elif angle > 67.5 and angle <= 112.5: sprite.play("front_idle")
	elif angle > 112.5 and angle <= 157.5:
		sprite.play("diagonal_front_idle")
		sprite.flip_h = true 
	elif angle > 157.5 or angle <= -157.5:
		sprite.play("side_idle")
		sprite.flip_h = true 
	elif angle > -157.5 and angle <= -112.5:
		sprite.play("diagonal_back_idle")
		sprite.flip_h = true 
	elif angle > -112.5 and angle <= -67.5: sprite.play("back_idle")
	elif angle > -67.5 and angle <= -22.5: sprite.play("diagonal_back_idle")
