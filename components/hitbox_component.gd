extends Area2D
class_name HitboxComponent

## Модуль 18: HitboxComponent
## Зона, которая ПОЛУЧАЕТ урон
## Добавляется к объектам, которые могут быть повреждены (игрок, враги с HP)

signal hit_received(damage: int, from: Node2D)


func _ready() -> void:
	# Добавляем в группу для идентификации
	add_to_group("hitbox")
	
	# Подключаем сигналы
	area_entered.connect(_on_area_entered)


## Когда в хитбокс входит другая область (hurtbox)
func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		var damage = area.damage
		hit_received.emit(damage, area.get_parent())


## Метод для внешнего нанесения урона
func receive_damage(damage: int, from: Node2D = null) -> void:
	hit_received.emit(damage, from)
