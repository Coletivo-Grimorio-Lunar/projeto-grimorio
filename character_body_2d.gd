extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -500.0
const VERTICAL_BOOST_FORCE = -700.0
const MAX_GRAPPLE_DISTANCE = 400.0
const SWING_ACCELERATION = 1200.0 # Aceleração extra gerada pelo jogador

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var is_grappling = false
var grapple_point = Vector2.ZERO
var rope_length = 0.0

# Referência ao nó Line2D que você criou como filho do Player
@onready var chicote_visual = $ChicoteVisual

func _ready():
	# Esconde o chicote no início do jogo
	chicote_visual.visible = false

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	# 1. INICIAR CHICOTE
	if Input.is_action_just_pressed("grapple"):
		var ponto_encontrado = encontrar_ponto_mais_proximo()
		if ponto_encontrado != null:
			start_grapple(ponto_encontrado.global_position)
		
	# 2. SOLTAR CHICOTE
	if Input.is_action_just_released("grapple") and is_grappling:
		stop_grapple()

	# 3. LÓGICA DE MOVIMENTO
	if is_grappling:
		# Lógica do Pêndulo
		var distance_to_point = global_position.distance_to(grapple_point)
		if distance_to_point > rope_length:
			var direction = global_position.direction_to(grapple_point)
			global_position = grapple_point - direction * rope_length
			
			var pendulum_velocity = velocity.project(direction.orthogonal())
			
			# Injeção de Velocidade: Acelera se o jogador apertar para os lados
			var input_dir = Input.get_axis("ui_left", "ui_right")
			if input_dir != 0:
				pendulum_velocity.x += input_dir * SWING_ACCELERATION * delta
				pendulum_velocity = pendulum_velocity.project(direction.orthogonal())
				
			velocity = pendulum_velocity
			
		# Impulso Vertical (Pular enquanto balança)
		if Input.is_action_just_pressed("jump"):
			stop_grapple()
			velocity.y = VERTICAL_BOOST_FORCE 
			
		# Atualiza a posição da linha do chicote na tela
		chicote_visual.clear_points()
		chicote_visual.add_point(Vector2.ZERO) # Origem (Jogador)
		chicote_visual.add_point(to_local(grapple_point)) # Destino (Ponto de Ancoragem)

	else:
		# Movimento Normal de Plataforma
		var direction = Input.get_axis("ui_left", "ui_right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

	# Aplica a física
	move_and_slide()


# --- FUNÇÕES AUXILIARES ---

func encontrar_ponto_mais_proximo() -> Node2D:
	var pontos = get_tree().get_nodes_in_group("grapple_points")
	var ponto_mais_proximo = null
	var menor_distancia = MAX_GRAPPLE_DISTANCE

	for ponto in pontos:
		var distancia = global_position.distance_to(ponto.global_position)
		if distancia < menor_distancia:
			menor_distancia = distancia
			ponto_mais_proximo = ponto

	return ponto_mais_proximo

func start_grapple(point: Vector2):
	is_grappling = true
	grapple_point = point
	rope_length = global_position.distance_to(grapple_point)
	chicote_visual.visible = true

func stop_grapple():
	is_grappling = false
	chicote_visual.visible = false
