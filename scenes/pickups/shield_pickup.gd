extends BasePickup
class_name ShieldPickup

## Пикап щита - временная неуязвимость


func apply_effect(player: Player) -> void:
	player.activate_shield()
