# Документация проекта OSD для QGroundControl

Этот каталог содержит всю документацию по разработке кастомного плагина OSD.

## 📁 Структура документации

### Активные документы

- **[implementation_plan.md](implementation_plan.md)** - Детальный план реализации плагина
  - Архитектурное описание
  - Этапы разработки (инфраструктура, C++ backend, QML frontend, ресурсы, CMake)
  - План верификации
  - Порядок выполнения

- **[walkthrough.md](walkthrough.md)** - Walkthrough реализации
  - Обзор выполненных задач
  - Созданные и модифицированные файлы
  - Архитектурные решения (MVC, plugin architecture, defensive programming)
  - Результаты сборки
  - Следующие шаги и план доработки

- **[task_checklist.md](task_checklist.md)** - Детальный чек-лист задач
  - Подготовительные работы
  - Инфраструктура плагина
  - C++ Backend (CustomOptions, CustomPlugin, OSDController)
  - QML Frontend (OSDSettings, FlyViewCustomLayer)
  - Ресурсы и CMake интеграция
  - План верификации

### Справочные документы

- **[Promt.md](Promt.md)** - Системный промпт проекта
  - Архитектурные принципы QGC
  - Plugin architecture (QGCCorePlugin, FirmwarePlugin, AutoPilotPlugin)
  - UI design patterns
  - QML entry points и controls
  - Coding style и unit tests

- **[AGENTS.md](AGENTS.md)** - Рекомендации для AI-агента
  - Ключевые паттерны QGC (Fact System, Plugins, Managers)
  - Структура кода
  - Часто встречающиеся ошибки
  - Coding style

- **[Recomendation.md](Recomendation.md)** - Черновик плана работы
  - Общая архитектура OSD-плагина
  - Структура каталогов
  - Пошаговая реализация

### Архивные документы

Папка **[old/](old/)** содержит устаревшие пошаговые инструкции:
- Шаг 1 - CustomOptions
- Шаг 2 - CustomPlugin
- Шаг 3 - OSDController
- Шаг 4 - OSDSettings
- Шаг 5 - OSDOverlay
- Шаг 6 - Подключение

### Ресурсы

- **i_ready.png** - Иконка состояния "готово"
- **i_none.png** - Иконка состояния "использовано"
- **free-icon-cyber-security-7150031.png** - Иконка для раздела OSD в Application Settings

## 🎯 Текущий статус проекта

**Готовность**: ~90%

### ✅ Выполнено
- Инфраструктура плагина (100%)
- C++ Backend: OSDController (95% - осталась реализация MAVLink команд)
- QML Frontend (100%)
- Ресурсы и иконки (100%)
- CMake интеграция (100%)
- Успешная компиляция (100%)

### ⚠️ Осталось
- Реализация MAVLink команд `MAV_CMD_DO_SET_SERVO` в `OSDController::setServo()`
- Тестирование с реальным vehicle или SITL
- Опционально: Fact System для сохранения preset'ов

## 📖 Быстрый старт

1. Прочитать [implementation_plan.md](implementation_plan.md) для понимания архитектуры
2. Изучить [walkthrough.md](walkthrough.md) для деталей реализации
3. Использовать [task_checklist.md](task_checklist.md) для отслеживания прогресса
4. Обратиться к [Promt.md](Promt.md) для понимания принципов QGC

## 🔗 Полезные ссылки

- QGC Developer Guide: https://dev.qgroundcontrol.com/
- MAVLink Specification: https://mavlink.io/
- Qt 6 Documentation: https://doc.qt.io/qt-6/

---

**Последнее обновление**: 08.12.2024
