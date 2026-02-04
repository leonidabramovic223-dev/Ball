extends CharacterBody2D
class_name Player

## Модуль 9: Player (игрок - светящийся шарик)

# Export переменные для настройки в инспекторе
@export var speed: float = 400.0
@export var max_health: int = 10
@export var shield_duration: float = 3.0
@export var invincibility_after_hit: float = 1.0

# Сигналы
signal health_changed(current: int, maximum: int)
signal died
signal shield_activated
signal shield_deactivated

# Текущее состояние
var current_health: int = 10
var is_invincible: bool = false
var has_shield: bool = false

# Ссылки на ноды
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var invincibility_timer: Timer = $InvincibilityTimer
@onready var shield_timer: Timer = $ShieldTimer
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)
	
	# Регистрируем игрока в GameManager
	GameManager.player = self
	
	# Подключаем таймеры
	invincibility_timer.timeout.connect(_on_invincibility_ended)
	shield_timer.timeout.connect(_on_shield_ended)


func _physics_process(_delta: float) -> void:
	# Получаем направление движения
	var direction = get_input_direction()
	
	# Применяем движение
	velocity = direction * speed
	move_and_slide()
	
	# Ограничиваем позицию экраном
	clamp_to_screen()


## Получить направление ввода
func get_input_direction() -> Vector2:
	var direction = Vector2.ZERO
	
	direction.x = Input.get_axis("move_left", "move_right")
	direction.y = Input.get_axis("move_up", "move_down")
	
	return direction.normalized()


## Ограничить игрока экраном
func clamp_to_screen() -> void:
	var viewport_size = get_viewport_rect().size
	var sprite_size = Vector2(32, 32)  # Примерный размер спрайта
	
	position.x = clamp(position.x, sprite_size.x / 2, viewport_size.x - sprite_size.x / 2)
	position.y = clamp(position.y, sprite_size.y / 2, viewport_size.y - sprite_size.y / 2)


## Получить урон
func take_damage(amount: int) -> void:
	if is_invincible or has_shield:
		return
	
	current_health -= amount
	current_health = max(current_health, 0)
	
	health_changed.emit(current_health, max_health)
	GameManager.health_changed.emit(current_health, max_health)
	
	if current_health <= 0:
		die()
	else:
		# Включаем временную неуязвимость
		start_invincibility(invincibility_after_hit)
		# Визуальный эффект
		flash_damage()


## Лечение
func heal(amount: int) -> void:
	current_health += amount
	current_health = min(current_health, max_health)
	health_changed.emit(current_health, max_health)
	GameManager.health_changed.emit(current_health, max_health)


## Смерть
func die() -> void:
	died.emit()
	GameManager.player_died()
	# Можно добавить анимацию смерти
	queue_free()


## Временная неуязвимость после урона
func start_invincibility(duration: float) -> void:
	is_invincible = true
	invincibility_timer.start(duration)


func _on_invincibility_ended() -> void:
	is_invincible = false
	# Убираем мигание
	modulate.a = 1.0


## Щит
func activate_shield() -> void:
	has_shield = true
	shield_timer.start(shield_duration)
	shield_activated.emit()
	# Визуальный эффект щита
	modulate = Color(0.5, 1.0, 1.0)


func _on_shield_ended() -> void:
	has_shield = false
	shield_deactivated.emit()
	modulate = Color.WHITE


## Визуальный эффект урона (мигание)
func flash_damage() -> void:
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property(self, "modulate:a", 0.3, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
