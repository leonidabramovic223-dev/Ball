extends Area2D
class_name EnemyBullet

## Модуль 11: Пуля врага

@export var speed: float = 300.0
@export var damage: int = 1

var direction: Vector2 = Vector2.DOWN


func _ready() -> void:
	# Подключаем сигнал столкновения
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	# Движение пули
	position += direction * speed * delta
	
	# Удаление за пределами экрана
	check_screen_bounds()


## Проверка выхода за экран
func check_screen_bounds() -> void:
	var viewport_size = get_viewport_rect().size
	
	if position.x < -50 or position.x > viewport_size.x + 50:
		queue_free()
	if position.y < -50 or position.y > viewport_size.y + 50:
		queue_free()


## Столкновение с телом (игрок)
func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_damage(damage)
		queue_free()


## Столкновение с областью (hitbox игрока)
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_hitbox"):
		var player = area.get_parent()
		if player is Player:
			player.take_damage(damage)
		queue_free()
