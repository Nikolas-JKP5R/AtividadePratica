class_name EnemyPatrol extends State

var dir: int = 1
var can_turn: bool = true

func physics_update(delta: float) -> void:
	var enemy := entity as CharacterBody2D

	# --- DETECÇÃO DE PAREDE ---
	if enemy.wall_check.is_colliding() and can_turn:
		dir *= -1
		enemy.turn_around()
		can_turn = false
	elif not enemy.wall_check.is_colliding():
		can_turn = true

	# --- MOVIMENTO ---
	enemy.velocity.x = dir * enemy.speed
	enemy.velocity += enemy.get_gravity() * delta
	enemy.move_and_slide()

	# --- GATILHO DE SAÍDA ---
	check_transition()

func check_transition() -> void:
	var player_node = get_tree().get_first_node_in_group("player")
	if player_node == null:
		return
	var enemy := entity as CharacterBody2D
	if enemy.global_position.distance_to(player_node.global_position) < 180:
		state_machine.transition_to("Chase")
