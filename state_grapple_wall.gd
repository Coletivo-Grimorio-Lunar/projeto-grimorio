extends State
class_name State_GrappleWall

var alvo_posicao: Vector2
var direcao_puxao: Vector2

# Distância em pixels para soltar a corda antes de bater o rosto no ponto.
# Isso garante que ele passe reto e fluido.
const RELEASE_DISTANCE: float = 60.0 

func enter():
	var ponto = player.encontrar_ponto_mais_proximo()
	if not ponto:
		transitioned.emit(self, "air")
		return

	alvo_posicao = ponto.global_position
	
	# Define a direção exata de onde o player está para onde ele vai
	direcao_puxao = player.global_position.direction_to(alvo_posicao)
	player.chicote_visual.visible = true

func physics_update(_delta: float):
	# 1. MOVER EM LINHA RETA (Velocidade Constante, Sem Desaceleração)
	# Aqui usamos uma velocidade fixa (ex: 1200) para o puxão. 
	# Como não adicionamos gravidade neste estado, ele vai reto como um míssil.
	player.velocity = direcao_puxao * 1200.0 
	player.move_and_slide()

	# 2. ATUALIZAR CHICOTE
	player.chicote_visual.clear_points()
	player.chicote_visual.add_point(Vector2.ZERO)
	player.chicote_visual.add_point(player.to_local(alvo_posicao))

	# 3. VERIFICAR SE DEVE SOLTAR A CORDA
	var distancia_atual = player.global_position.distance_to(alvo_posicao)
	
	# Se chegou perto o suficiente DO PONTO, ou se BATEU numa parede/chão antes
	if distancia_atual <= RELEASE_DISTANCE or player.is_on_wall() or player.is_on_floor():
		_soltar_e_voar()

func _soltar_e_voar():
	# Injeta a força massiva na mesma direção e devolve pro estado de pulo
	player.velocity = direcao_puxao * player.grapple_boost_force
	transitioned.emit(self, "air")

func exit():
	player.chicote_visual.visible = false
