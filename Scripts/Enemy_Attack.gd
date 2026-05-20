class_name EnemyAttack extends State

@onready var timer: Timer = $Timer

func enter(_msg := {}) -> void:
	entity.velocity.y = -350
	
	# 3. Inicia a contagem regressiva para sair do estado
	timer.start()

func physics_update(delta: float) -> void:
	# Mantém a gravidade agindo durante o ataque
	entity.velocity += entity.get_gravity() * delta
	entity.move_and_slide()

# Sinal do Timer!
func _on_timer_timeout() -> void:
	state_machine.transition_to("Chase")
