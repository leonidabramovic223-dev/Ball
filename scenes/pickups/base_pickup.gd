extends Area2D
class_name BasePickup

## Модуль 13: BasePickup
## Базовый класс для всех бонусов

@export var bob_amplitude: float = 5.0  # Амплитуда покачивания
@export var bob_speed: float = 3.0       # Скорость покачивания
@export var rotation_speed: float = 1.0  # Скорость вращения

var initial_y: float = 0.0
var time: float = 0.0

signal picked_up(by: Node2D)


func _ready() -> void:
	initial_y = position.y
	
	# Подключаем сигналы
	body_entered.connect(_on_body_entered)
	
	# Добавляем в группу пикапов
	add_to_group("pickups")


func _process(delta: float) -> void:
	time += delta
	
	# Анимация покачивания
	position.y = initial_y + sin(time * bob_speed) * bob_amplitude
	
	# Анимация вращения (опционально)
	if rotation_speed > 0:
		rotation += rotation_speed * delta


## Столкновение с игроком
func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		apply_effect(body)
		picked_up.emit(body)
		# Эффект подбора
		play_pickup_effect()
		queue_free()


## Применить эффект (переопределяется в наследниках)
func apply_effect(_player: Player) -> void:
	pass


## Визуальный эффект подбора
func play_pickup_effect() -> void:
	# Можно добавить particles или звук
	pass
