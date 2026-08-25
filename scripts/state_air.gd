extends State
class_name State_Air

# Mapeamento: Chave (Enum do Ponto) -> Valor (Nome do Estado na FSM)
const GRAPPLE_STATES_MAP: Dictionary = {
	PontoAncoragem.TipoMovimento.PENDULO_HORIZONTAL: "grapplependulum",
	PontoAncoragem.TipoMovimento.PUXAO_PAREDE: "grapplewall",
	PontoAncoragem.TipoMovimento.PUXAO_VERTICAL: "grapplevertical",
	PontoAncoragem.TipoMovimento.HOMMING_ATTACK: "hommingAttack"
}

func physics_update(delta: float):
	# Aplica gravidade
	player.velocity.y += player.gravity * delta
	
	# CONTROLE AÉREO COM INÉRCIA:
	var direction = Input.get_axis("ui_left", "ui_right")
	
	if direction != 0:
		# Aceleração no ar (Ajuste esse 1200.0 se quiser mais controle)
		# O move_toward vai levar a velocidade atual até a speed de forma suave.
		# Se a velocidade já for maior que a speed (devido ao gancho), ele não freia bruscamente.
		player.velocity.x = move_toward(player.velocity.x, direction * player.speed, 1200.0 * delta)
	else:
		# Atrito no ar: Desacelera suavemente se soltar o direcional
		player.velocity.x = move_toward(player.velocity.x, 0, 800.0 * delta)
		
	player.move_and_slide()

	# Transições ao tocar o chão
	if player.is_on_floor():
		if direction == 0:
			transitioned.emit(self, "idle")
		else:
			transitioned.emit(self, "move")
		return

# Iniciar Chicote (Arquitetura Inteligente via Dicionário)
	if Input.is_action_just_pressed("grapple"):
		var ponto = player.encontrar_ponto_mais_proximo()

		if ponto and GRAPPLE_STATES_MAP.has(ponto.tipo_movimento):

		# REGRA DE DESIGN: O jogador DEVE estar abaixo da linha do ponto.
		# (Y do jogador precisa ser MAIOR que o Y do ponto)
			if player.global_position.y > ponto.global_position.y:
				var proximo_estado = GRAPPLE_STATES_MAP[ponto.tipo_movimento]
				transitioned.emit(self, proximo_estado)
			else:
				# Opcional: Adicionar um som de "falha" aqui no futuro para dar feedback ao jogador
				pass 
				
		return
