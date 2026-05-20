# Enemy.gd
extends CharacterBody2D

@export var speed: float = 60.0
@export var gravity: float = 800.0
@export var attack_cooldown: float = 2.5
@export var hp: int = 3
@export var projectile_scene: PackedScene

@onready var floor_check_left: RayCast2D = $FloorCheckLeft
@onready var floor_check_right: RayCast2D = $FloorCheckRight
@onready var wall_check: RayCast2D = $WallCheck

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_area: Area2D = $AttackArea

enum State { PATROL, ALERT, ATTACK, DEAD }
var state: State = State.PATROL

var direction: int = 1
var player = null

var player_in_detection: bool = false
var player_in_attack: bool = false

var attack_timer: float = 0.0


func _ready() -> void:

	# Detection Area
	detection_area.body_entered.connect(_on_detection_area_body_entered)
	detection_area.body_exited.connect(_on_detection_area_body_exited)

	# Attack Area
	attack_area.body_entered.connect(_on_attack_area_body_entered)
	attack_area.body_exited.connect(_on_attack_area_body_exited)
	print("Detection collision mask: ", detection_area.collision_mask)
	print("Detection monitoring: ", detection_area.monitoring)

func _physics_process(delta: float) -> void:

	if state == State.DEAD:
		return

	_apply_gravity(delta)
	_update_state()
	_process_state(delta)

	move_and_slide()


func _apply_gravity(delta: float) -> void:

	if not is_on_floor():
		velocity.y += gravity * delta


func _update_state() -> void:

	if hp <= 0:
		_change_state(State.DEAD)
		return

	match state:

		State.PATROL:
			if player_in_detection:
				_change_state(State.ALERT)

		State.ALERT:
			if not player_in_detection:
				_change_state(State.PATROL)

			elif player_in_attack:
				_change_state(State.ATTACK)

		State.ATTACK:
			if not player_in_detection:
				_change_state(State.PATROL)

			elif not player_in_attack:
				_change_state(State.ALERT)


func _process_state(delta: float) -> void:

	match state:

		State.PATROL:
			_state_patrol()

		State.ALERT:
			_state_alert()

		State.ATTACK:
			_state_attack(delta)

		State.DEAD:
			pass


func _change_state(new_state: State) -> void:

	state = new_state

	if new_state == State.DEAD:
		velocity = Vector2.ZERO
		queue_free()


func _state_patrol() -> void:

	wall_check.target_position.x = abs(wall_check.target_position.x) * direction

	var floor_check = floor_check_right if direction == 1 else floor_check_left

	if not floor_check.is_colliding() or wall_check.is_colliding():

		direction *= -1

		wall_check.target_position.x = abs(wall_check.target_position.x) * direction

	velocity.x = speed * direction


func _state_alert() -> void:

	velocity.x = 0.0

	if player:
		direction = sign(player.global_position.x - global_position.x)


func _state_attack(delta: float) -> void:

	velocity.x = 0.0

	if player:
		direction = sign(player.global_position.x - global_position.x)

	attack_timer -= delta

	if attack_timer <= 0.0:

		_shoot_projectile()

		attack_timer = attack_cooldown


func _shoot_projectile() -> void:

	if not projectile_scene or not player:
		return

	var proj = projectile_scene.instantiate()

	get_tree().current_scene.add_child(proj)

	proj.global_position = global_position

	# Define o alvo
	proj.target = player

	# Direção inicial
	var dir: Vector2 = (player.global_position - global_position).normalized()

	# Inicializa o projétil
	proj.init(dir)

	print("PROJETIL DISPARADO")


func take_damage(amount: int = 1) -> void:

	if state == State.DEAD:
		return

	hp -= amount

	if hp <= 0:
		_change_state(State.DEAD)


# =========================
# DETECTION AREA
# =========================

func _on_detection_area_body_entered(body) -> void:

	print("DETECTION AREA COLIDIU COM: ", body.name)

	if body.is_in_group("player"):


		player_in_detection = true
		player = body

		print("PLAYER ENTROU NA DETECTION AREA")


func _on_detection_area_body_exited(body) -> void:

	print("SAIU DA DETECTION AREA: ", body.name)

	if body.is_in_group("player"):

		player_in_detection = false

		print("PLAYER SAIU DA DETECTION AREA")


# =========================
# ATTACK AREA
# =========================

func _on_attack_area_body_entered(body) -> void:

	print("ATTACK AREA COLIDIU COM: ", body.name)

	if body.is_in_group("player"):

		player_in_attack = true

		print("PLAYER ENTROU NA ATTACK AREA")


func _on_attack_area_body_exited(body) -> void:

	print("SAIU DA ATTACK AREA: ", body.name)

	if body.is_in_group("player"):

		player_in_attack = false

		print("PLAYER SAIU DA ATTACK AREA")
