extends State
class_name State_GrapplePull

var target_box: RigidBody2D

func enter():
	target_box = player.encontrar_alvo("pullables")
	if target_box:
		player.chicote_visual.visible = true
		# Aplica força na caixa na direção do jogador
		var pull_direction = target_box.global_position.direction_to(player.global_position)
		target_box.apply_central_impulse(pull_direction * player.pull_force)
	else:
		transitioned.emit(self, "idle")

func physics_update(_delta: float):
	# Desacelera o jogador para que ele finque o pé no chão ao puxar
	player.velocity.x = move_toward(player.velocity.x, 0, player.speed)
	player.move_and_slide()
	
	if target_box:
		player.chicote_visual.clear_points()
		player.chicote_visual.add_point(Vector2.ZERO)
		player.chicote_visual.add_point(player.to_local(target_box.global_position))
		
	# Sai do estado quando o jogador soltar o botão de chicote
	if Input.is_action_just_released("grapple"):
		transitioned.emit(self, "idle")

func exit():
	player.chicote_visual.visible = false
	player.chicote_visual.clear_points()
