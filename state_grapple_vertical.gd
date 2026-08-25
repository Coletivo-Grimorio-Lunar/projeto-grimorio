extends State
class_name State_GrappleVertical

var alvo_posicao: Vector2
var tween: Tween

func enter():
	var ponto = player.encontrar_ponto_mais_proximo()
	
	# Validação de Segurança e Regra de Design
	if not ponto:
		transitioned.emit(self, "air")
		return
		
	# Regra: O ponto DEVE estar acima do jogador.
	# Lembrete de Engine: No Godot 2D, o eixo Y cresce para baixo. 
	# Portanto, um Y menor significa que está mais alto na tela.
	if ponto.global_position.y >= player.global_position.y:
		transitioned.emit(self, "air")
		return

	alvo_posicao = ponto.global_position
	
	# Trava a física e prepara o visual
	player.velocity = Vector2.ZERO
	player.chicote_visual.visible = true
	player.chicote_visual.clear_points()
	player.chicote_visual.add_point(Vector2.ZERO)
	player.chicote_visual.add_point(player.to_local(alvo_posicao))

	# Cria a animação de subida (Puxão)
	tween = create_tween()
	# TRANS_CUBIC dá um efeito de arrancada rápida com uma leve desaceleração no topo
	tween.tween_property(player, "global_position", alvo_posicao, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.finished.connect(_on_chegou_no_topo)

func physics_update(_delta: float):
	# Mantém o chicote visualmente conectado ao ponto durante a subida
	player.chicote_visual.set_point_position(1, player.to_local(alvo_posicao))

func _on_chegou_no_topo():
	# O EFEITO BATMAN: Em vez de só soltar o jogador, nós o arremessamos para cima!
	# Aproveitamos a variável vertical_boost_force que já estava no player.gd
	player.velocity.y = player.vertical_boost_force
	transitioned.emit(self, "air")

func exit():
	# Segurança para resetar o chicote e o Tween caso o jogador tome dano ou pause
	if tween and tween.is_running():
		tween.kill()
	player.chicote_visual.visible = false
