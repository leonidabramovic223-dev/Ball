extends Node

## Модуль 1: GameManager (autoload)
## Управление состоянием игры, переходы между сценами

# Состояния игры
enum GameState {
	MENU,
	PLAYING,
	PAUSED,
	GAME_OVER,
	LEVEL_COMPLETE
}

# Сигналы
signal game_started
signal game_paused(is_paused: bool)
signal game_over
signal level_completed(level_num: int)
signal health_changed(current: int, maximum: int)
signal enemy_killed

# Текущее состояние
var current_level: int = 1
var game_state: GameState = GameState.MENU
var total_enemies: int = 0
var killed_enemies: int = 0

# Ссылка на игрока
var player: CharacterBody2D = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and game_state == GameState.PLAYING:
		pause_game(true)
	elif event.is_action_pressed("pause") and game_state == GameState.PAUSED:
		pause_game(false)


## Начать игру
func start_game() -> void:
	current_level = 1
	killed_enemies = 0
	game_state = GameState.PLAYING
	game_started.emit()
	load_level(current_level)


## Пауза
func pause_game(pause: bool) -> void:
	if pause:
		game_state = GameState.PAUSED
		get_tree().paused = true
	else:
		game_state = GameState.PLAYING
		get_tree().paused = false
	game_paused.emit(pause)


## Загрузить уровень
func load_level(level_num: int) -> void:
	current_level = level_num
	killed_enemies = 0
	game_state = GameState.PLAYING
	
	var level_path = "res://scenes/levels/level_%02d.tscn" % level_num
	
	# Проверяем существует ли уровень
	if ResourceLoader.exists(level_path):
		get_tree().change_scene_to_file(level_path)
	else:
		# Если уровня нет, загружаем тестовый
		get_tree().change_scene_to_file("res://scenes/main/game.tscn")


## Перезапустить уровень
func restart_level() -> void:
	game_state = GameState.PLAYING
	get_tree().paused = false
	get_tree().reload_current_scene()


## Вернуться в главное меню
func go_to_main_menu() -> void:
	game_state = GameState.MENU
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")


## Вызывается когда игрок умирает
func player_died() -> void:
	game_state = GameState.GAME_OVER
	game_over.emit()


## Вызывается когда враг убит
func on_enemy_killed() -> void:
	killed_enemies += 1
	enemy_killed.emit()
	
	# Проверяем победу
	if killed_enemies >= total_enemies and total_enemies > 0:
		level_complete()


## Уровень пройден
func level_complete() -> void:
	game_state = GameState.LEVEL_COMPLETE
	level_completed.emit(current_level)


## Следующий уровень
func next_level() -> void:
	current_level += 1
	if current_level > 10:
		# Игра пройдена
		go_to_main_menu()
	else:
		load_level(current_level)


## Регистрация врагов на уровне
func register_enemies(count: int) -> void:
	total_enemies = count
	killed_enemies = 0
