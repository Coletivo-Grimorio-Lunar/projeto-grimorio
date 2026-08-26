extends CharacterBody2D
class_name Player # Dar um nome à classe é essencial para a FSM acessar este nó

@export_category("Movimento Padrão")
@export var speed: float = 300.0
@export var jump_velocity: float = -600.0
@export var gravity: float = 980.0 

@export_category("Chicote e Pêndulo")
@export var vertical_boost_force: float = -700.0
@export var max_grapple_distance: float = 400.0
@export var swing_acceleration: float = 1200.0
@export var grapple_boost_force: float = 1000.0 # Ajuste para dar mais ou menos inércia

@onready var chicote_visual: Line2D = $ChicoteVisual

func _ready():
	chicote_visual.visible = false

# --- FUNÇÕES AUXILIARES ---

func encontrar_ponto_mais_proximo() -> Node2D: # Ou PontoAncoragem se estiver tipado
	var pontos = get_tree().get_nodes_in_group("grapple_points")
	var ponto_mais_proximo = null
	var menor_distancia = max_grapple_distance

	for ponto in pontos:
		var distancia = global_position.distance_to(ponto.global_position)
		if distancia < menor_distancia:
			# NOVO: Só confirma se não tiver parede no meio
			if _tem_linha_de_visao(ponto):
				menor_distancia = distancia
				ponto_mais_proximo = ponto

	return ponto_mais_proximo
	
@export_category("Combate e Interação")
@export var homing_speed: float = 1500.0
@export var pull_force: float = 800.0

# --- NOVAS FUNÇÕES AUXILIARES ---

func encontrar_alvo(grupo: String) -> Node2D:
	var alvos = get_tree().get_nodes_in_group(grupo)
	var alvo_mais_proximo = null
	var menor_distancia = max_grapple_distance
	
	for alvo in alvos:
		var distancia = global_position.distance_to(alvo.global_position)
		if distancia < menor_distancia:
			# NOVO: Só confirma se não tiver parede no meio
			if _tem_linha_de_visao(alvo):
				menor_distancia = distancia
				alvo_mais_proximo = alvo

	return alvo_mais_proximo
	
# --- NOVO: SISTEMA DE LINHA DE VISÃO ---

func _tem_linha_de_visao(alvo: Node2D) -> bool:
	# Acessa o motor de física do mundo atual
	var space_state = get_world_2d().direct_space_state
	
	# Cria um raio traçado da posição do player até o alvo
	var query = PhysicsRayQueryParameters2D.create(global_position, alvo.global_position)
	
	# 1. EXCLUSÃO: Ignora a colisão do próprio player e do alvo (para o raio não bater neles mesmos)
	query.exclude = [self, alvo]
	
	# 2. MÁSCARA: Checa colisão APENAS com o cenário (paredes/chão). 
	# O valor 1 representa a Layer 1 (Collision Layer padrão do TileSet no Godot).
	# Se o seu TileSet de parede estiver em outra camada (ex: Camada 3), mude aqui.
	query.collision_mask = 1 
	
	# Dispara o raio e guarda o que ele acertou num dicionário
	var resultado = space_state.intersect_ray(query)
	
	# Se o dicionário estiver vazio, o raio não bateu em nenhuma parede. O caminho está livre!
	return resultado.is_empty()
