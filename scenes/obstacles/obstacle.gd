extends StaticBody2D
class_name Obstacle

## Модуль 12: Препятствие
## Статичный объект, наносящий урон при столкновении

@export var damage: int = 1
@export var damage_interval: float = 0.5  # Интервал между нанесением урона

var can_damage: bool = true

@onready var hitbox: Area2D = $Hitbox
@onready var damage_timer: Timer = $DamageTimer


func _ready() -> void:
	if hitbox:
		hitbox.body_entered.connect(_on_body_entered)
		hitbox.body_exited.connect(_on_body_exited)
	
	if damage_timer:
		damage_timer.wait_time = damage_interval
		damage_timer.timeout.connect(_on_damage_timer_timeout)


var player_in_area: Player = null


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player_in_area = body
		deal_damage_to_player()
		damage_timer.start()


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player_in_area = null
		damage_timer.stop()


func _on_damage_timer_timeout() -> void:
	if player_in_area and is_instance_valid(player_in_area):
		deal_damage_to_player()


func deal_damage_to_player() -> void:
	if player_in_area and is_instance_valid(player_in_area):
		player_in_area.take_damage(damage)
