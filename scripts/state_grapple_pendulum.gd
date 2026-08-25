extends State
class_name State_GrapplePendulum

var pivot: Vector2
var radius: float
var tween: Tween
var current_angle: float # Nova variável para guardar o ângulo do Tween

func enter():
	var ponto = player.encontrar_ponto_mais_proximo()
	if not ponto:
		transitioned.emit(self, "air")
		return

	# Define o centro e o raio
	pivot = ponto.global_position
	radius = player.global_position.distance_to(pivot)
	player.chicote_visual.visible = true

	# Calcula os ângulos
	var start_angle = pivot.angle_to_point(player.global_position)
	var end_angle = PI - start_angle 
	current_angle = start_angle # Inicializa na posição atual

	# Inicia a animação, mas alterando apenas a nossa VARIÁVEL current_angle
	tween = create_tween()
	tween.tween_property(self, "current_angle", end_angle, 1.0).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.finished.connect(_on_terminou_pendulo)

func physics_update(delta: float):
	# 1. Calcula qual é a posição alvo neste exato frame baseada no ângulo
	var direcao = Vector2(cos(current_angle), sin(current_angle))
	var target_pos = pivot + (direcao * radius)

	# 2. Transforma a distância até o alvo em velocidade para o motor físico
	player.velocity = (target_pos - player.global_position) / delta
	player.move_and_slide()

	# 3. INTERRUPÇÃO FÍSICA: Se no meio do arco ele bater numa parede ou chão, solta a corda!
	if player.is_on_wall() or player.is_on_floor():
		transitioned.emit(self, "air")
		return

	# 4. Atualiza o visual do chicote
	player.chicote_visual.clear_points()
	player.chicote_visual.add_point(Vector2.ZERO)
	player.chicote_visual.add_point(player.to_local(pivot))

func _on_terminou_pendulo():
	transitioned.emit(self, "air")

func exit():
	if tween and tween.is_running():
		tween.kill()
	player.chicote_visual.visible = false
