extends State
class_name State_Air

# Mapeamento: Chave (Enum do Ponto) -> Valor (Nome do Estado na FSM)
const GRAPPLE_STATES_MAP: Dictionary = {
	PontoAncoragem.TipoMovimento.PUXAO_PAREDE: "grapplewall",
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
		print("--- TENTATIVA DE GANCHO INICIADA ---")
		
		var ponto = player.encontrar_ponto_mais_proximo()
		if ponto and GRAPPLE_STATES_MAP.has(ponto.tipo_movimento):
			if player.global_position.y > ponto.global_position.y:
				transitioned.emit(self, GRAPPLE_STATES_MAP[ponto.tipo_movimento])
			else:
				print("Falha: Jogador está acima do ponto de ancoragem.")
			return
			
		print("Nenhum ponto de cenário. Buscando inimigo...")
		var inimigo = player.encontrar_alvo("enemies")
		
		if inimigo:
			print("SUCESSO: Inimigo encontrado! Trocando de estado...")
			# Lembre-se de checar se a string abaixo bate com o nome do nó na cena
			transitioned.emit(self, "homingattack") 
		else:
			print("FALHA: Nenhum inimigo no grupo 'enemies' a menos de ", player.max_grapple_distance, " pixels.")
