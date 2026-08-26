extends State
class_name State_Idle

# Mapeamento: Chave (Enum do Ponto) -> Valor (Nome do Estado na FSM)
const GRAPPLE_STATES_MAP: Dictionary = {
	PontoAncoragem.TipoMovimento.PUXAO_PAREDE: "grapplewall",
	PontoAncoragem.TipoMovimento.HOMMING_ATTACK: "hommingAttack"
}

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
		
	# Iniciar Chicote (Arquitetura Inteligente via Dicionário)
	if Input.is_action_just_pressed("grapple"):
		print("--- TENTATIVA DE GANCHO INICIADA (IDLE) ---")
		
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
			# Agora usando o nome correto em minúsculas que resolvemos antes
			transitioned.emit(self, "homingattack") 
		else:
			print("FALHA: Nenhum inimigo no grupo 'enemies' a menos de ", player.max_grapple_distance, " pixels.")
