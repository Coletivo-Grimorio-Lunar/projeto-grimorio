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

func encontrar_ponto_mais_proximo() -> PontoAncoragem:
	var pontos = get_tree().get_nodes_in_group("grapple_points")
	var ponto_mais_proximo: PontoAncoragem = null
	var menor_distancia = max_grapple_distance

	for ponto in pontos:
		var distancia = global_position.distance_to(ponto.global_position)
		if distancia < menor_distancia:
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
			menor_distancia = distancia
			alvo_mais_proximo = alvo

	return alvo_mais_proximo
