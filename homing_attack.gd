extends State
class_name State_HomingAttack

var alvo: Node2D
var velocidade_inicial: Vector2
var direcao_puxao: Vector2

# Distância para confirmar o acerto no inimigo
const RELEASE_DISTANCE: float = 60.0

func enter():
	# Busca o inimigo no grupo "enemies" usando a função já existente no Player
	alvo = player.encontrar_alvo("enemies")

	if not alvo:
		transitioned.emit(self, "air")
		return

	# 3. PRESERVAÇÃO DE VELOCIDADE:
	# Armazena a velocidade do momento EXATO em que o gancho foi acionado
	velocidade_inicial = player.velocity
	player.chicote_visual.visible = true

func physics_update(_delta: float):
	# Proteção: caso o inimigo morra por outro motivo antes do player chegar
	if not is_instance_valid(alvo):
		transitioned.emit(self, "air")
		return

	# 1. MOVER EM LINHA RETA E SEGUIR O ALVO (Homing)
	# Diferente do puxão de parede, aqui atualizamos a direção a cada frame
	# para caso o inimigo esteja se movendo.
	direcao_puxao = player.global_position.direction_to(alvo.global_position)
	player.velocity = direcao_puxao * player.homing_speed
	player.move_and_slide()

	# ATUALIZAR CHICOTE
	player.chicote_visual.clear_points()
	player.chicote_visual.add_point(Vector2.ZERO)
	player.chicote_visual.add_point(player.to_local(alvo.global_position))

	# VERIFICAR SE O ALVO FOI ATINGIDO
	var distancia_atual = player.global_position.distance_to(alvo.global_position)
	
	if distancia_atual <= RELEASE_DISTANCE or player.get_slide_collision_count() > 0:
		_quicar_e_matar()

func _quicar_e_matar():
	# 1. DESLIGAR COLISÃO IMEDIATAMENTE (O Segredo!)
	if is_instance_valid(alvo):
		# Desativa a colisão física do inimigo no mesmo instante para o player não "esbarrar" no cadáver
		var shape = alvo.get_node_or_null("CollisionShape2D")
		if shape:
			shape.set_deferred("disabled", true)
			
		# Executa a morte
		if alvo.has_method("die"):
			alvo.die()
		else:
			pass
			#alvo.queue_free()

	# 2. "QUICAR" (Impulso Vertical)
	player.velocity.y = player.vertical_boost_force

	# 3. IMPULSIONAR PARA FRENTE (Preservando ou Injetando Inércia)
	# Se ele já estava muito rápido (ex: emendou um gancho no outro), mantemos a velocidade.
	if abs(velocidade_inicial.x) > player.speed:
		player.velocity.x = velocidade_inicial.x
	else:
		# Se ele estava devagar, injetamos a inércia massiva do gancho na direção do ataque.
		var direcao_ataque = sign(direcao_puxao.x)
		if direcao_ataque == 0: direcao_ataque = 1 # Proteção contra eixo zerado
		
		# Usa a mesma variável de inércia do gancho de parede para manter o padrão
		player.velocity.x = direcao_ataque * player.grapple_boost_force

	# Devolve para o estado aéreo com a nova inércia livre de obstáculos
	transitioned.emit(self, "air")

func exit():
	player.chicote_visual.visible = false
