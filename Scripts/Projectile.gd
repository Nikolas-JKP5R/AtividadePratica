extends Area2D

@export var speed: float = 80.0
@export var turn_speed: float = 90.0
@export var lifetime: float = 6.0
@export var damage: int = 1

var target = null  # ← sem tipo aqui

var _velocity: Vector2 = Vector2.ZERO
var _timer: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func init(direction: Vector2) -> void:
	_velocity = direction.normalized()

func _physics_process(delta: float) -> void:
	_timer += delta
	if _timer >= lifetime:
		queue_free()
		return

	if is_instance_valid(target):
		var desired: Vector2 = (target.global_position - global_position).normalized()
		_velocity = _velocity.rotated(
			clamp(
				_velocity.angle_to(desired),
				-deg_to_rad(turn_speed) * delta,
				deg_to_rad(turn_speed) * delta
			)
		)
	position += _velocity * speed * delta

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()
	elif not body.is_in_group("enemy"):
		queue_free()
