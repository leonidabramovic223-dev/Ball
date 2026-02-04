extends BasePickup
class_name HealthPickup

## Пикап здоровья - восстанавливает 1 HP

@export var heal_amount: int = 1


func apply_effect(player: Player) -> void:
	player.heal(heal_amount)
