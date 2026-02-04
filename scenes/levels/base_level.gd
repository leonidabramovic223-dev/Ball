extends Node2D
class_name BaseLevel

## Модуль 16: BaseLevel (шаблон уровня)
## Базовый класс для всех уровней

# Export переменные для настройки уровня
@export var level_number: int = 1
@export var enemy_speed_multiplier: float = 1.0
@export var enemies_can_shoot: bool = false
@export var shoot_interval_multiplier: float = 1.0

@onready var enemies_node: Node2D = $Enemies
@onready var pickups_node: Node2D = $Pickups

var player_scene: PackedScene = preload("res://scenes/player/player.tscn")


func _ready() -> void:
	spawn_player()
	setup_enemies()
	var enemy_count = count_enemies()
	GameManager.register_enemies(enemy_count)
	GameManager.current_level = level_number


func spawn_player() -> void:
	var player = player_scene.instantiate()
	player.position = Vector2(960, 900)
	add_child(player)


func setup_enemies() -> void:
	if not enemies_node:
		return
	for enemy in enemies_node.get_children():
		if enemy is BaseEnemy:
			enemy.speed *= enemy_speed_multiplier
			if enemies_can_shoot and enemy.can_shoot:
				enemy.shoot_interval *= shoot_interval_multiplier
			elif not enemies_can_shoot:
				enemy.can_shoot = false
			if not enemy.died.is_connected(_on_enemy_died):
				enemy.died.connect(_on_enemy_died)


func count_enemies() -> int:
	if not enemies_node:
		return 0
	var count = 0
	for child in enemies_node.get_children():
		if child is BaseEnemy:
			count += 1
	return count


func _on_enemy_died() -> void:
	await get_tree().process_frame
	var remaining = count_enemies()
	if remaining == 0:
		GameManager.level_complete()
