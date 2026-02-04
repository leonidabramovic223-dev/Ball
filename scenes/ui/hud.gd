extends CanvasLayer
class_name HUD

## Модуль 14: HUD (игровой интерфейс)
## Показывает HP, уровень, кнопку паузы

# Ссылки на ноды
@onready var hearts_container: HBoxContainer = $MarginContainer/VBoxContainer/HeartsContainer
@onready var level_label: Label = $MarginContainer/VBoxContainer/LevelLabel
@onready var shield_icon: TextureRect = $MarginContainer/VBoxContainer/ShieldIcon
@onready var pause_button: Button = $PauseButton
@onready var game_over_panel: Panel = $GameOverPanel
@onready var level_complete_panel: Panel = $LevelCompletePanel

# Настройки
@export var max_hearts: int = 10
@export var heart_full_color: Color = Color(1.0, 0.2, 0.2)
@export var heart_empty_color: Color = Color(0.3, 0.3, 0.3)

var heart_labels: Array[Label] = []


func _ready() -> void:
	# Создаём сердечки
	create_hearts()
	
	# Скрываем панели
	if game_over_panel:
		game_over_panel.visible = false
	if level_complete_panel:
		level_complete_panel.visible = false
	if shield_icon:
		shield_icon.visible = false
	
	# Подключаем сигналы GameManager
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.game_over.connect(_on_game_over)
	GameManager.level_completed.connect(_on_level_completed)
	
	# Подключаем кнопку паузы
	if pause_button:
		pause_button.pressed.connect(_on_pause_pressed)
	
	# Обновляем номер уровня
	update_level_label()


## Создать сердечки HP
func create_hearts() -> void:
	# Очищаем контейнер
	for child in hearts_container.get_children():
		child.queue_free()
	heart_labels.clear()
	
	# Создаём сердечки
	for i in range(max_hearts):
		var heart = Label.new()
		heart.text = "♥"
		heart.add_theme_font_size_override("font_size", 32)
		heart.add_theme_color_override("font_color", heart_full_color)
		hearts_container.add_child(heart)
		heart_labels.append(heart)


## Обновить отображение HP
func _on_health_changed(current: int, _maximum: int) -> void:
	for i in range(heart_labels.size()):
		if i < current:
			heart_labels[i].add_theme_color_override("font_color", heart_full_color)
		else:
			heart_labels[i].add_theme_color_override("font_color", heart_empty_color)


## Обновить номер уровня
func update_level_label() -> void:
	if level_label:
		level_label.text = "Уровень: %d" % GameManager.current_level


## Показать/скрыть иконку щита
func show_shield(show: bool) -> void:
	if shield_icon:
		shield_icon.visible = show


## Кнопка паузы
func _on_pause_pressed() -> void:
	GameManager.pause_game(true)


## Game Over
func _on_game_over() -> void:
	if game_over_panel:
		game_over_panel.visible = true


## Уровень пройден
func _on_level_completed(_level: int) -> void:
	if level_complete_panel:
		level_complete_panel.visible = true


## Кнопка рестарта (Game Over)
func _on_restart_pressed() -> void:
	GameManager.restart_level()


## Кнопка следующего уровня
func _on_next_level_pressed() -> void:
	GameManager.next_level()


## Кнопка главного меню
func _on_menu_pressed() -> void:
	GameManager.go_to_main_menu()
