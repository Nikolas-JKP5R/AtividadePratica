class_name State extends Node
var state_machine: Node # Referência à máquina
var entity: CharacterBody2D # Referência ao inimigo

func enter(_msg := {}) -> void: pass
func exit() -> void: pass
func update(_delta: float) -> void: pass
func physics_update(_delta: float) -> void: pass
