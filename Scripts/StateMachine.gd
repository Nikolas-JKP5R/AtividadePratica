class_name StateMachine extends Node
@export var initial_state: State
@onready var state: State = initial_state

func _ready() -> void:
	await owner.ready # Espera o Inimigo carregar
	for child in get_children():
		child.state_machine = self
		child.entity = owner # Passa o inimigo para o estado
		child.entity = owner as CharacterBody2D
	state.enter()

func _physics_process(delta: float) -> void:
	state.physics_update(delta)
	
func transition_to(target_state_name: String, msg: Dictionary = {}) -> void:
	if not has_node(target_state_name): return
	state.exit()
	state = get_node(target_state_name)
	state.enter(msg)
