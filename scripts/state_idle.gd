extends State
class_name State_Idle

func physics_update(_delta: float):
	# Desacelera até parar
	player.velocity.x = move_toward(player.velocity.x, 0, player.speed)
	player.move_and_slide()

	# Transições de queda ou pulo
	if not player.is_on_floor():
		transitioned.emit(self, "air")
		return
		
	if Input.is_action_just_pressed("jump"):
		player.velocity.y = player.jump_velocity
		transitioned.emit(self, "air")
		return

	# Iniciar Movimento
	if Input.get_axis("ui_left", "ui_right") != 0:
		transitioned.emit(self, "move")
		return
		
	# Iniciar Chicote
	if Input.is_action_just_pressed("grapple") and player.encontrar_ponto_mais_proximo():
		transitioned.emit(self, "grappleswing")
