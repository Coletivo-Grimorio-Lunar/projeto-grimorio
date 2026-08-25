extends State
class_name State_HomingAttack

var enemy_target: Node2D

func enter():
	enemy_target = player.encontrar_alvo("enemies")
	if enemy_target:
		player.chicote_visual.visible = true
	else:
		transitioned.emit(self, "air")

func physics_update(_delta: float):
	if not enemy_target:
		transitioned.emit(self, "air")
		return
		
	# Anula a gravidade e avança em linha reta para o inimigo
	var direction = player.global_position.direction_to(enemy_target.global_position)
	player.velocity = direction * player.homing_speed
	player.move_and_slide()
	
	# Desenha o chicote guiando o jogador
	player.chicote_visual.clear_points()
	player.chicote_visual.add_point(Vector2.ZERO)
	player.chicote_visual.add_point(player.to_local(enemy_target.global_position))

	# Verifica se chegou perto o suficiente do inimigo para causar dano
	var distance = player.global_position.distance_to(enemy_target.global_position)
	if distance < 50.0: # Distância de impacto
		# TODO: Chamar função de dano no inimigo aqui
		player.velocity.y = player.jump_velocity # Pulo automático após acertar
		transitioned.emit(self, "air")

func exit():
	player.chicote_visual.visible = false
	player.chicote_visual.clear_points()
