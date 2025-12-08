# OSD Plugin для QGroundControl

Кастомный плагин для управления 5 сервоприводами через MAVLink интерфейс.

## 📋 Описание

Плагин добавляет функционал управления сервоприводами в QGroundControl:
- **Application Settings**: Страница настроек с 5 слайдерами для управления PWM сигналами
- **Fly View Overlay**: Полупрозрачная панель с индикатором статуса подключения
- **MAVLink Integration**: Отправка команд `MAV_CMD_DO_SET_SERVO` (в разработке)

## 🚀 Текущий статус

**Готовность**: ~90%

### ✅ Реализовано
- ✅ Инфраструктура custom плагина
- ✅ C++ контроллер `OSDController` с валидацией
- ✅ QML интерфейсы (Settings + Fly View Overlay)
- ✅ Ресурсы и иконки
- ✅ CMake интеграция
- ✅ Успешная компиляция

### ⚠️ В разработке
- ⏳ MAVLink команды для управления сервоприводами

## 📁 Структура проекта

```
custom/
├── CMakeLists.txt              # Конфигурация сборки
├── custom.qrc                  # Qt ресурсы
├── src/
│   ├── CustomPlugin.cc/h       # Основной плагин (модифицирован)
│   └── osd-overlay/
│       ├── OSDController.cc    # C++ контроллер
│       └── OSDController.h
├── qml/
│   ├── OSDSettings.qml         # Страница настроек
│   └── FlyViewCustomLayer.qml  # Оверлей Fly View
└── images/
    └── osd/
        ├── i_ready.png
        ├── i_none.png
        └── osd_icon.png

pdocs/                          # Документация
├── README.md                   # Навигация по документации
├── implementation_plan.md      # План реализации
├── walkthrough.md              # Описание выполненной работы
├── task_checklist.md           # Чек-лист задач
├── Promt.md                    # Системный промпт QGC
├── AGENTS.md                   # QGC Quick Reference
└── old/                        # Архивные документы
```

## 🛠️ Технологии

- **C++20** - Backend логика
- **Qt 6.10** - Framework
- **QML** - UI интерфейс
- **CMake** - Система сборки
- **MAVLink** - Протокол связи с дроном

## 📖 Документация

Полная документация находится в [`pdocs/`](pdocs/):

| Документ | Описание |
|----------|----------|
| [`pdocs/README.md`](pdocs/README.md) | Навигация по документации |
| [`pdocs/implementation_plan.md`](pdocs/implementation_plan.md) | Детальный план реализации |
| [`pdocs/walkthrough.md`](pdocs/walkthrough.md) | Описание выполненной работы |
| [`pdocs/task_checklist.md`](pdocs/task_checklist.md) | Чек-лист задач с прогрессом |

## 🏗️ Архитектура

### Plugin-based подход
- Использование официальной QGC plugin architecture
- Все изменения в директории `custom/`
- Resource override для `FlyViewCustomLayer.qml`

### MVC паттерн
- **Model**: `OSDController` (C++) - бизнес-логика
- **View**: QML файлы (UI)
- **Controller**: Qt signals/slots

### Defensive Programming
- Null-check для `activeVehicle()`
- Валидация диапазонов (index: 1-5, PWM: 800-2200)
- Логирование всех действий

## 🧪 Сборка проекта

```bash
# Конфигурация
cmake -B build/Release -DCMAKE_BUILD_TYPE=Release -DQGC_STABLE_BUILD=ON

# Компиляция
cmake --build build/Release --config Release -j$(nproc)

# Запуск
./build/Release/QGroundControl
```

## 📝 Следующие шаги

1. **Реализовать MAVLink команды** (высокий приоритет)
   - Изучить API `Vehicle::sendMavCommand()`
   - Реализовать отправку `MAV_CMD_DO_SET_SERVO`
   - Тестирование с SITL/реальным аппаратом

2. **Расширить функционал** (опционально)
   - Сохранение preset'ов через Fact System
   - Индикаторы текущих позиций серв
   - Safety Lock механизм

3. **Тестирование**
   - Тест с подключенным SITL
   - Проверка MAVLink команд
   - Тест на разных разрешениях

## 🔗 Полезные ссылки

- [QGC Developer Guide](https://dev.qgroundcontrol.com/)
- [MAVLink Protocol](https://mavlink.io/)
- [Qt 6 Documentation](https://doc.qt.io/qt-6/)

## 📄 Лицензия

Проект следует лицензированию QGroundControl (Apache 2.0 / GPL v3)

---

**Дата создания**: 08.12.2024  
**Статус**: В разработке (90% готовности)
