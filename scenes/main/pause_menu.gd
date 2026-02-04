extends CanvasLayer

## Модуль 6: Меню паузы


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	GameManager.game_paused.connect(_on_game_paused)


func _on_game_paused(is_paused: bool) -> void:
	visible = is_paused


func _on_resume_pressed() -> void:
	GameManager.pause_game(false)


func _on_restart_pressed() -> void:
	GameManager.restart_level()


func _on_menu_pressed() -> void:
	GameManager.go_to_main_menu()
