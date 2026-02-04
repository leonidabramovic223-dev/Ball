extends Area2D
class_name HurtboxComponent

## Модуль 19: HurtboxComponent
## Зона, которая НАНОСИТ урон
## Добавляется к объектам, которые могут нанести урон (враги, пули, препятствия)

@export var damage: int = 1
@export var destroy_on_hit: bool = false

signal hit_dealt(to: Node2D)


func _ready() -> void:
	# Добавляем в группу для идентификации
	add_to_group("hurtbox")
	
	# Подключаем сигналы
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


## Когда hurtbox входит в область (hitbox)
func _on_area_entered(area: Area2D) -> void:
	if area is HitboxComponent:
		hit_dealt.emit(area.get_parent())
		
		if destroy_on_hit:
			get_parent().queue_free()


## Когда hurtbox касается тела
func _on_body_entered(body: Node2D) -> void:
	hit_dealt.emit(body)
	
	if destroy_on_hit:
		get_parent().queue_free()
