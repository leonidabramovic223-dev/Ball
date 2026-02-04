extends Node2D

## Скрипт тестового уровня / основной игровой сцены

@export var enemy_scene: PackedScene
@export var spawn_interval: float = 2.0
@export var level_number: int = 1

@onready var enemies_node: Node2D = $Enemies
@onready var spawn_timer: Timer = $EnemySpawnTimer


func _ready() -> void:
	# Считаем начальных врагов
	var enemy_count = count_enemies()
	GameManager.register_enemies(enemy_count)
	
	# Подключаем сигнал смерти каждого врага
	connect_enemy_signals()
	
	# Настраиваем таймер спавна (опционально)
	if spawn_timer:
		spawn_timer.wait_time = spawn_interval
		spawn_timer.timeout.connect(_on_spawn_timer_timeout)


## Подсчёт врагов
func count_enemies() -> int:
	var count = 0
	for child in enemies_node.get_children():
		if child is BaseEnemy:
			count += 1
	return count


## Подключение сигналов смерти врагов
func connect_enemy_signals() -> void:
	for enemy in enemies_node.get_children():
		if enemy is BaseEnemy:
			if not enemy.died.is_connected(_on_enemy_died):
				enemy.died.connect(_on_enemy_died)


func _on_enemy_died() -> void:
	# Проверяем, остались ли враги
	await get_tree().process_frame  # Ждём удаления врага
	
	var remaining = count_enemies()
	
	if remaining == 0:
		GameManager.level_complete()


func _on_spawn_timer_timeout() -> void:
	# Можно добавить динамический спавн врагов
	pass


## Спавн врага в случайной позиции сверху
func spawn_enemy() -> void:
	if enemy_scene == null:
		enemy_scene = load("res://scenes/enemies/base_enemy.tscn")
	
	var enemy = enemy_scene.instantiate()
	enemy.position.x = randf_range(100, get_viewport_rect().size.x - 100)
	enemy.position.y = -50
	enemy.died.connect(_on_enemy_died)
	enemies_node.add_child(enemy)
	
	# Обновляем счётчик
	GameManager.total_enemies += 1
