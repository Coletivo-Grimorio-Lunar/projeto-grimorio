extends Area2D
class_name PontoAncoragem

# Usamos um Enum (lista de opções) para o Level Designer escolher no Inspector
enum TipoMovimento {
	PENDULO_HORIZONTAL,
	PUXAO_PAREDE,
	PUXAO_VERTICAL,
	HOMMING_ATTACK
}

@export var tipo_movimento: TipoMovimento = TipoMovimento.PENDULO_HORIZONTAL
