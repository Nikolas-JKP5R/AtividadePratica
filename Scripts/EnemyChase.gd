class_name EnemyChase extends State

func physics_update(delta: float) -> void:
	var enemy := entity as CharacterBody2D
	var player_node = get_tree().get_first_node_in_group("player")
	
	if player_node == null:
		state_machine.transition_to("EnemyPatrol")
		return
	
	# --- DIREÇÃO ATÉ O PLAYER ---
	var direction = sign(player_node.global_position.x - enemy.global_position.x)
	
	# --- VIRA O SPRITE SE MUDOU DE DIREÇÃO ---
	if direction != 0 and direction != sign(enemy.velocity.x):
		enemy.turn_around()
	
	# --- MOVIMENTO ---
	enemy.velocity.x = direction * enemy.speed * 1.5
	enemy.velocity += enemy.get_gravity() * delta
	enemy.move_and_slide()
	
	# --- GATILHO: Perto o suficiente para atacar ---
	var distance = enemy.global_position.distance_to(player_node.global_position)
	if distance < 40:
		state_machine.transition_to("EnemyAttack")
	
	# --- GATILHO: Longe demais, volta ao patrol ---
	if distance > 300:
		state_machine.transition_to("EnemyPatrol")
