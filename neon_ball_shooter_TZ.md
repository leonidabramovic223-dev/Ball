# Техническое задание: Neon Ball Shooter

## 1. Общее описание

**Жанр:** Top-down shooter / Arcade  
**Платформы:** PC (Windows/Linux), Mobile (Android/iOS)  
**Движок:** Godot 4.5.1  
**Визуальный стиль:** Неоновый (glow-эффекты, тёмный фон, яркие контуры)

### Концепция
Игрок управляет светящимся шариком, который движется по экрану снизу вверх (или статично внизу). Навстречу летят враги и препятствия. Шарик должен уворачиваться и выживать. Враги наносят урон при столкновении и (с 3 уровня) стреляют. С каждым уровнем сложность растёт.

---

## 2. Игровые механики

### 2.1 Игрок (шарик)
| Параметр | Значение |
|----------|----------|
| HP | 10 сердечек |
| Скорость | Настраиваемая в инспекторе |
| Управление PC | Стрелки / WASD |
| Управление Mobile | Виртуальный джойстик |

### 2.2 Враги
| Параметр | Описание |
|----------|----------|
| Урон | Настраиваемый (export var) |
| Скорость | Увеличивается с уровнем |
| Стрельба | Включается с 3 уровня |
| Паттерны | Прямое движение, зигзаг, преследование (опционально) |

### 2.3 Препятствия
- Статичные объекты на карте
- Наносят урон при столкновении
- Настраиваемый урон

### 2.4 Пикапы (бонусы)
| Тип | Эффект |
|-----|--------|
| Сердечко | +1 HP (не выше максимума) |
| Щит | Временная неуязвимость (3-5 сек) |

### 2.5 Уровни
- 10 уровней, каждый в отдельном файле (.tscn)
- Враги расставлены вручную на карте
- Условие победы: уничтожить всех врагов / дойти до конца
- Условие поражения: HP = 0

---

## 3. Прогрессия сложности

| Уровень | Скорость врагов | Враги стреляют | Особенности |
|---------|-----------------|----------------|-------------|
| 1-2 | Базовая | Нет | Обучение, мало врагов |
| 3-5 | +20% | Да (медленно) | Больше врагов |
| 6-8 | +40% | Да (быстрее) | Сложные паттерны |
| 9-10 | +60% | Да (часто) | Максимум врагов |

---

## 4. Архитектура проекта (модули)

```
neon_ball_shooter/
├── project.godot
│
├── autoloads/                    # Глобальные синглтоны
│   ├── game_manager.gd          # Модуль 1: Управление состоянием игры
│   ├── audio_manager.gd         # Модуль 2: Звуки и музыка
│   └── save_manager.gd          # Модуль 3: Сохранение прогресса
│
├── scenes/
│   ├── main/
│   │   ├── main_menu.tscn       # Модуль 4: Главное меню
│   │   ├── game.tscn            # Модуль 5: Основная игровая сцена
│   │   ├── pause_menu.tscn      # Модуль 6: Меню паузы
│   │   ├── game_over.tscn       # Модуль 7: Экран проигрыша
│   │   └── level_complete.tscn  # Модуль 8: Экран победы
│   │
│   ├── player/
│   │   ├── player.tscn          # Модуль 9: Игрок (шарик)
│   │   └── player.gd
│   │
│   ├── enemies/
│   │   ├── base_enemy.tscn      # Модуль 10: Базовый враг (родитель)
│   │   ├── base_enemy.gd
│   │   ├── enemy_basic.tscn     # Простой враг
│   │   ├── enemy_shooter.tscn   # Стреляющий враг
│   │   └── enemy_fast.tscn      # Быстрый враг
│   │
│   ├── projectiles/
│   │   ├── enemy_bullet.tscn    # Модуль 11: Пули врагов
│   │   └── enemy_bullet.gd
│   │
│   ├── obstacles/
│   │   ├── obstacle.tscn        # Модуль 12: Препятствия
│   │   └── obstacle.gd
│   │
│   ├── pickups/
│   │   ├── base_pickup.tscn     # Модуль 13: Бонусы
│   │   ├── health_pickup.tscn
│   │   └── shield_pickup.tscn
│   │
│   ├── ui/
│   │   ├── hud.tscn             # Модуль 14: Игровой интерфейс
│   │   ├── hud.gd
│   │   ├── health_bar.tscn      # Сердечки HP
│   │   ├── virtual_joystick.tscn # Модуль 15: Виртуальный джойстик
│   │   └── virtual_joystick.gd
│   │
│   └── levels/
│       ├── base_level.tscn      # Модуль 16: Базовый уровень (шаблон)
│       ├── base_level.gd
│       ├── level_01.tscn        # Уровни 1-10
│       ├── level_02.tscn
│       ├── level_03.tscn
│       ├── level_04.tscn
│       ├── level_05.tscn
│       ├── level_06.tscn
│       ├── level_07.tscn
│       ├── level_08.tscn
│       ├── level_09.tscn
│       └── level_10.tscn
│
├── components/                   # Переиспользуемые компоненты
│   ├── health_component.gd      # Модуль 17: Компонент здоровья
│   ├── hitbox_component.tscn    # Модуль 18: Получение урона
│   ├── hurtbox_component.tscn   # Модуль 19: Нанесение урона
│   └── movement_component.gd    # Модуль 20: Компонент движения
│
├── resources/                    # Ресурсы данных
│   ├── enemy_data.gd            # Класс данных врага
│   ├── level_data.gd            # Класс данных уровня
│   └── game_settings.gd         # Настройки игры
│
├── assets/
│   ├── sprites/
│   ├── audio/
│   │   ├── sfx/
│   │   └── music/
│   ├── fonts/
│   └── shaders/
│       └── neon_glow.gdshader   # Модуль 21: Неоновый шейдер
│
└── export/                       # Настройки экспорта
```

---

## 5. Описание модулей

### Модуль 1: GameManager (autoload)
**Файл:** `autoloads/game_manager.gd`

**Ответственность:**
- Хранение текущего состояния игры (меню, игра, пауза, game over)
- Текущий уровень
- Переходы между сценами
- Сигналы глобальных событий

```gdscript
# Интерфейс
signal game_started
signal game_paused(is_paused: bool)
signal game_over
signal level_completed(level_num: int)

var current_level: int = 1
var game_state: GameState = GameState.MENU

func start_game() -> void
func pause_game(pause: bool) -> void
func load_level(level_num: int) -> void
func restart_level() -> void
func go_to_main_menu() -> void
```

---

### Модуль 2: AudioManager (autoload)
**Файл:** `autoloads/audio_manager.gd`

**Ответственность:**
- Воспроизведение звуков (SFX)
- Воспроизведение музыки
- Управление громкостью

```gdscript
func play_sfx(sfx_name: String) -> void
func play_music(music_name: String) -> void
func set_sfx_volume(volume: float) -> void
func set_music_volume(volume: float) -> void
```

---

### Модуль 3: SaveManager (autoload)
**Файл:** `autoloads/save_manager.gd`

**Ответственность:**
- Сохранение прогресса (открытые уровни)
- Загрузка прогресса
- Настройки (громкость, управление)

```gdscript
var unlocked_levels: int = 1
var settings: Dictionary

func save_progress() -> void
func load_progress() -> void
func save_settings() -> void
func load_settings() -> void
```

---

### Модуль 9: Player (игрок)
**Файл:** `scenes/player/player.gd`  
**Наследует:** `CharacterBody2D`

**Export-переменные:**
```gdscript
@export var speed: float = 300.0
@export var max_health: int = 10
@export var shield_duration: float = 3.0
@export var invincibility_after_hit: float = 1.0
```

**Ответственность:**
- Движение (стрелки / джойстик)
- Получение урона
- Активация щита
- Визуальные эффекты (мигание при уроне, свечение щита)

**Сигналы:**
```gdscript
signal health_changed(current: int, max: int)
signal died
signal shield_activated
signal shield_deactivated
```

---

### Модуль 10: BaseEnemy (базовый враг)
**Файл:** `scenes/enemies/base_enemy.gd`  
**Наследует:** `CharacterBody2D`

**Export-переменные:**
```gdscript
@export var speed: float = 100.0
@export var damage: int = 1
@export var can_shoot: bool = false
@export var shoot_interval: float = 2.0
@export var bullet_speed: float = 200.0
```

**Ответственность:**
- Движение к игроку / вниз
- Стрельба (если включена)
- Нанесение урона при столкновении
- Уничтожение при выходе за экран

**Сигналы:**
```gdscript
signal died
```

---

### Модуль 11: EnemyBullet (пуля врага)
**Файл:** `scenes/projectiles/enemy_bullet.gd`  
**Наследует:** `Area2D`

**Export-переменные:**
```gdscript
@export var speed: float = 200.0
@export var damage: int = 1
```

---

### Модуль 13: Pickups (бонусы)
**Файл:** `scenes/pickups/base_pickup.gd`  
**Наследует:** `Area2D`

**Типы:**
- `HealthPickup` — восстанавливает 1 HP
- `ShieldPickup` — активирует временный щит

---

### Модуль 14: HUD (интерфейс)
**Файл:** `scenes/ui/hud.gd`

**Показывает:**
- Сердечки HP (10 штук)
- Иконка щита (когда активен)
- Номер уровня
- Кнопка паузы

---

### Модуль 15: VirtualJoystick
**Файл:** `scenes/ui/virtual_joystick.gd`  
**Наследует:** `Control`

**Ответственность:**
- Обработка тач-ввода
- Возврат вектора направления
- Автоскрытие на PC

```gdscript
func get_direction() -> Vector2
```

---

### Модуль 16: BaseLevel (шаблон уровня)
**Файл:** `scenes/levels/base_level.gd`  
**Наследует:** `Node2D`

**Export-переменные:**
```gdscript
@export var level_number: int = 1
@export var enemy_speed_multiplier: float = 1.0
@export var enemies_can_shoot: bool = false
```

**Ответственность:**
- Спавн игрока
- Отслеживание врагов (победа когда все убиты)
- Границы уровня

---

### Модуль 17: HealthComponent
**Файл:** `components/health_component.gd`  
**Наследует:** `Node`

Универсальный компонент здоровья для игрока и (в будущем) врагов.

```gdscript
@export var max_health: int = 10
var current_health: int

signal health_changed(current: int, max: int)
signal died

func take_damage(amount: int) -> void
func heal(amount: int) -> void
func set_invincible(duration: float) -> void
```

---

### Модуль 18-19: Hitbox / Hurtbox
Система столкновений:
- **Hitbox** — зона, которая ПОЛУЧАЕТ урон (у игрока)
- **Hurtbox** — зона, которая НАНОСИТ урон (у врагов, пуль)

Используют слои коллизий:
- Layer 1: Player
- Layer 2: Enemies  
- Layer 3: PlayerBullets (если добавим)
- Layer 4: EnemyBullets
- Layer 5: Pickups
- Layer 6: Obstacles

---

### Модуль 21: Neon Shader
**Файл:** `assets/shaders/neon_glow.gdshader`

Визуальный эффект свечения для:
- Игрока
- Врагов
- Пуль
- UI-элементов

---

## 6. Порядок разработки (роадмап)

### Фаза 1: Ядро (MVP)
1. ✅ Структура проекта
2. [ ] GameManager (базовый)
3. [ ] Player (движение + HP)
4. [ ] BaseEnemy (движение + урон)
5. [ ] Простой уровень для теста
6. [ ] HUD (сердечки)

### Фаза 2: Боевая система
7. [ ] EnemyBullet
8. [ ] Стреляющие враги
9. [ ] HealthComponent
10. [ ] Hitbox/Hurtbox система
11. [ ] Pickups (HP + щит)

### Фаза 3: Уровни
12. [ ] BaseLevel шаблон
13. [ ] Level 1-3 (без стрельбы врагов)
14. [ ] Level 4-7 (с стрельбой)
15. [ ] Level 8-10 (максимум сложности)

### Фаза 4: UI и меню
16. [ ] Main Menu
17. [ ] Pause Menu
18. [ ] Game Over / Level Complete
19. [ ] Virtual Joystick

### Фаза 5: Полировка
20. [ ] Neon шейдер
21. [ ] AudioManager + звуки
22. [ ] SaveManager
23. [ ] Тестирование баланса

---

## 7. Технические требования

### Разрешение
- Базовое: 1920x1080
- Режим растяжения: `canvas_items`
- Аспект: `keep_height`

### Управление (InputMap)
```
move_up:    W, Arrow Up
move_down:  S, Arrow Down
move_left:  A, Arrow Left
move_right: D, Arrow Right
pause:      Escape, P
```

### Производительность
- Целевой FPS: 60
- Оптимизация: Object pooling для пуль (опционально)

---

## 8. Расширения (на будущее)

- [ ] Магазин улучшений между уровнями
- [ ] Очки / монеты
- [ ] Игрок может стрелять
- [ ] Боссы
- [ ] Дополнительные типы врагов
- [ ] Достижения
- [ ] Таблица лидеров

---

## 9. Контрольные вопросы

Перед началом разработки подтверди:

1. Шарик движется по всему экрану или только в нижней части?
2. Враги уничтожаются при столкновении с игроком или только наносят урон и летят дальше?
3. Условие победы уровня — убить всех врагов или просто выжить определённое время?
4. Камера статична или следует за игроком?

---

*Документ готов к использованию. Начинай с Фазы 1!*
