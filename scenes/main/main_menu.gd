extends Control

## Модуль 4: Главное меню


func _on_play_pressed() -> void:
	GameManager.start_game()


func _on_quit_pressed() -> void:
	get_tree().quit()
