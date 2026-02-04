extends CharacterBody2D
class_name BaseEnemy

## Модуль 10: BaseEnemy (базовый враг)
## Наследуется для создания разных типов врагов

# Export переменные
@export var speed: float = 100.0
@export var damage: int = 1
@export var can_shoot: bool = false
@export var shoot_interval: float = 2.0
@export var bullet_speed: float = 200.0

# Паттерны движения
enum MovementPattern {
	STRAIGHT_DOWN,  # Прямо вниз
	ZIGZAG,         # Зигзаг
	CHASE           # Преследование игрока
}

@export var movement_pattern: MovementPattern = MovementPattern.STRAIGHT_DOWN
@export var zigzag_amplitude: float = 100.0
@export var zigzag_frequency: float = 2.0

# Сигналы
signal died

# Внутренние переменные
var initial_x: float = 0.0
var time_alive: float = 0.0
var bullet_scene: PackedScene = null

# Ссылки на ноды
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var shoot_timer: Timer = $ShootTimer
@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
	initial_x = position.x
	
	# Настраиваем стрельбу
	if can_shoot:
		shoot_timer.wait_time = shoot_interval
		shoot_timer.timeout.connect(_on_shoot_timer_timeout)
		shoot_timer.start()
	
	# Подключаем хитбокс
	if hitbox:
		hitbox.body_entered.connect(_on_hitbox_body_entered)
	
	# Загружаем сцену пули
	if can_shoot and ResourceLoader.exists("res://scenes/projectiles/enemy_bullet.tscn"):
		bullet_scene = load("res://scenes/projectiles/enemy_bullet.tscn")


func _physics_process(delta: float) -> void:
	time_alive += delta
	
	# Движение в зависимости от паттерна
	match movement_pattern:
		MovementPattern.STRAIGHT_DOWN:
			move_straight_down()
		MovementPattern.ZIGZAG:
			move_zigzag()
		MovementPattern.CHASE:
			move_chase()
	
	move_and_slide()
	
	# Проверяем выход за экран
	check_screen_bounds()


## Прямое движение вниз
func move_straight_down() -> void:
	velocity = Vector2(0, speed)


## Движение зигзагом
func move_zigzag() -> void:
	var offset_x = sin(time_alive * zigzag_frequency) * zigzag_amplitude
	position.x = initial_x + offset_x
	velocity = Vector2(0, speed)


## Преследование игрока
func move_chase() -> void:
	if GameManager.player and is_instance_valid(GameManager.player):
		var direction = (GameManager.player.position - position).normalized()
		velocity = direction * speed
	else:
		velocity = Vector2(0, speed)


## Проверка выхода за границы экрана
func check_screen_bounds() -> void:
	var viewport_size = get_viewport_rect().size
	
	# Если враг ушёл за нижнюю границу - удаляем
	if position.y > viewport_size.y + 100:
		queue_free()


## Столкновение с игроком
func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_damage(damage)
		die()


## Стрельба
func _on_shoot_timer_timeout() -> void:
	if can_shoot and bullet_scene:
		shoot()


func shoot() -> void:
	if bullet_scene == null:
		return
	
	var bullet = bullet_scene.instantiate()
	bullet.position = position + Vector2(0, 30)  # Немного ниже центра врага
	bullet.damage = 1
	bullet.speed = bullet_speed
	
	# Направление к игроку
	if GameManager.player and is_instance_valid(GameManager.player):
		bullet.direction = (GameManager.player.position - position).normalized()
	else:
		bullet.direction = Vector2.DOWN
	
	get_parent().add_child(bullet)


## Смерть врага
func die() -> void:
	died.emit()
	GameManager.on_enemy_killed()
	# Можно добавить эффект взрыва
	queue_free()


## Получить урон (для будущего, если добавим стрельбу игрока)
func take_damage(amount: int) -> void:
	die()
