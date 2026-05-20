class_name Enemy extends CharacterBody2D

@export var speed: float = 100.0
# Se o seu inimigo usa sensores, pegue eles aqui:

@onready var wall_check: RayCast2D = $WallCheck
@onready var sprite: Sprite2D = $Sprite2D

# Variável de Lógica: guarda quem está sendo focado
var target: Node2D = null

func turn_around() -> void:
	sprite.flip_h = !sprite.flip_h
	# Inverte os sensores matematicamente
	if wall_check: wall_check.target_position.x *= -1
