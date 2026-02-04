extends Node
class_name HealthComponent

## Модуль 17: HealthComponent
## Универсальный компонент здоровья для любых объектов

@export var max_health: int = 10

var current_health: int
var is_invincible: bool = false

# Сигналы
signal health_changed(current: int, maximum: int)
signal died
signal damage_taken(amount: int)
signal healed(amount: int)


func _ready() -> void:
	current_health = max_health


## Получить урон
func take_damage(amount: int) -> void:
	if is_invincible:
		return
	
	current_health -= amount
	current_health = max(current_health, 0)
	
	damage_taken.emit(amount)
	health_changed.emit(current_health, max_health)
	
	if current_health <= 0:
		died.emit()


## Лечение
func heal(amount: int) -> void:
	var old_health = current_health
	current_health += amount
	current_health = min(current_health, max_health)
	
	var actual_heal = current_health - old_health
	if actual_heal > 0:
		healed.emit(actual_heal)
		health_changed.emit(current_health, max_health)


## Полное восстановление
func heal_full() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


## Установить неуязвимость на время
func set_invincible(duration: float) -> void:
	is_invincible = true
	await get_tree().create_timer(duration).timeout
	is_invincible = false


## Мгновенная неуязвимость (без таймера)
func set_invincible_state(state: bool) -> void:
	is_invincible = state


## Получить процент здоровья (0.0 - 1.0)
func get_health_percent() -> float:
	return float(current_health) / float(max_health)


## Проверка жив ли объект
func is_alive() -> bool:
	return current_health > 0
