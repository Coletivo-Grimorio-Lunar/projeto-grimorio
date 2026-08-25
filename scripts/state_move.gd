extends State
class_name State_Move

func physics_update(_delta: float):
	var direction = Input.get_axis("ui_left", "ui_right")
	
	if direction == 0:
		transitioned.emit(self, "idle")
		return
		
	player.velocity.x = direction * player.speed
	player.move_and_slide()

	# Transições
	if not player.is_on_floor():
		transitioned.emit(self, "air")
		return
		
	if Input.is_action_just_pressed("jump"):
		player.velocity.y = player.jump_velocity
		transitioned.emit(self, "air")
		return

	if Input.is_action_just_pressed("grapple") and player.encontrar_ponto_mais_proximo():
		transitioned.emit(self, "grappleswing")
