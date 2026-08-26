extends Area2D
class_name PontoAncoragem

# Usamos um Enum (lista de opções) para o Level Designer escolher no Inspector
enum TipoMovimento {
	PUXAO_PAREDE,
	HOMMING_ATTACK
}

@export var tipo_movimento: TipoMovimento = TipoMovimento.PUXAO_PAREDE
