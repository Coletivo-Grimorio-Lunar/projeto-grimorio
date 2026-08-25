extends Node
class_name State

var player: Player # Referência ao nó principal

# Sinal emitido quando este estado quer mudar para outro
signal transitioned(state, new_state_name)

func enter():
	pass # O que acontece ao entrar no estado

func exit():
	pass # O que acontece ao sair do estado

func update(_delta: float):
	pass # Equivalente ao _process

func physics_update(_delta: float):
	pass # Equivalente ao _physics_process
