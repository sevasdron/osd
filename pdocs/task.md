# Создание плагина OSD для QGroundControl

## 🎯 Цель проекта
Создать кастомный плагин **OSD** для QGroundControl с функционалом управления 5 сервоприводами через MAVLink, следуя официальной plugin-based архитектуре QGC.

**Название плагина**: OSD  
**Главный файл плагина**: `custom/src/OsdPlugin.h` (QGCCorePlugin)  
**Директория функционала**: `custom/src/osd-overlay/`

---

## 📋 Детальный чек-лист

### 1. Подготовительные работы
- [ ] Изучить системный промпт проекта (`Promt.md`)
- [ ] Изучить рекомендации AGENTS.md
- [ ] Изучить архитектуру `custom-example`
- [ ] Подготовить иконки в pdocs (i_ready.png, i_none.png)
- [ ] Скопировать `custom-example/` в `custom/`
- [ ] Настроить базовую структуру проекта

### 2. Инфраструктура плагина
- [ ] Создать `custom/CMakeLists.txt` на основе `custom-example`
- [ ] Создать `custom/custom.qrc` для ресурсов
- [ ] Настроить `QML_IMPORT_PATH` для кастомных QML-модулей
- [ ] Добавить `CUSTOM_DEFINITIONS` с `QGC_CUSTOM_BUILD`

### 3. C++ Backend - Классы плагина

#### 3.1 QGCCorePlugin (OsdPlugin) - В КОРНЕ src/
- [ ] Создать `custom/src/OsdPlugin.h` (корень src/)
- [ ] Создать `custom/src/OsdPlugin.cc` (корень src/)
- [ ] Реализовать `QGCOptions* options()`
- [ ] Настроить `OsdOptions` с `flyViewOverlay`
- [ ] Зарегистрировать CustomOverrideInterceptor для resource overrides
- [ ] Переопределить `settingsPages()` для добавления Settings UI

#### 3.2 Settings (FactSystem)
- [ ] Создать `custom/src/osd-overlay/ServoControlSettings.h`
- [ ] Создать `custom/src/osd-overlay/ServoControlSettings.cc`
- [ ] Создать JSON-файл `custom/src/osd-overlay/resources/ServoControl.SettingsGroup.json`
- [ ] Настроить Fact для 5 кнопок (каналы, PWM, иконки, labels)
- [ ] Зарегистрировать SettingsGroup в QGC
- [ ] Подключить сигнал `parametersReady` для безопасной работы с Fact

#### 3.3 Controller
- [ ] Создать `custom/src/osd-overlay/ServoControlController.h`
- [ ] Создать `custom/src/osd-overlay/ServoControlController.cc`
- [ ] Реализовать Q_INVOKABLE методы для QML:
  - [ ] `sendServoCommand(int channel, int pwm)`
  - [ ] `toggleSafetyLock()`
- [ ] Добавить MAVLink команды (MAV_CMD_DO_SET_SERVO)
- [ ] Проверить firmware compatibility через FirmwarePlugin
- [ ] Подключить к `Vehicle* activeVehicle` с null-check
- [ ] Использовать `cookedValue` для UI, `rawValue` для MAVLink
- [ ] Валидация входных данных (диапазон PWM: 1000-2000, channel: 1-16)
- [ ] Обработка ошибок MAVLink команд
- [ ] Логирование через `QGC_LOGGING_CATEGORY(OsdLog, "qgc.osd")`

### 4. QML Frontend - Пользовательский интерфейс

#### 4.1 Основные компоненты
- [ ] Создать `custom/src/osd-overlay/qml/ServoControlPanel.qml` (главная панель)
- [ ] Создать `custom/src/osd-overlay/qml/ServoControlButton.qml` (кнопка серво)
- [ ] Создать `custom/src/osd-overlay/qml/SafetyLockButton.qml` (safety lock с slider)
- [ ] Использовать QGCPalette для всех цветов (no hardcoded colors)
- [ ] Использовать ScreenTools для sizing (no raw pixels)
- [ ] Адаптивная верстка через QtQuick.Layouts для tablet/desktop/phone
- [ ] Поддержка light/dark theme через QGCPalette

#### 4.2 Fly View Overlay
- [ ] Создать `custom/src/osd-overlay/qml/ServoControlOverlay.qml`
- [ ] Зарегистрировать в `OsdOptions.flyViewOverlay`
- [ ] Реализовать динамический UI через Repeater

#### 4.3 Settings UI
- [ ] Создать `custom/src/osd-overlay/qml/ServoControlSettingsPage.qml`
- [ ] Добавить в Application Settings через `OsdPlugin::settingsPages()`
- [ ] Использовать QGCViewPanel + FactPanelController для работы с Fact System
- [ ] Реализовать UI для конфигурации 5 кнопок (labels, channels, PWM values, icons)

### 5. Ресурсы

#### 5.1 Иконки
- [ ] Подготовить `i_none.png` (состояние после использования)
- [ ] Подготовить `i_ready.png` (состояние до использования)
- [ ] Скопировать из `pdocs/` в `custom/src/osd-overlay/resources/`
- [ ] Зарегистрировать в `custom.qrc` с префиксом `/Custom`
- [ ] Настроить алиасы ресурсов для переопределения дефолтных иконок (если требуется)

#### 5.2 QML Ресурсы
- [ ] Добавить все QML-файлы в `custom.qrc`
- [ ] Настроить алиасы ресурсов

### 6. Интеграция в QGC

#### 6.1 CMake Integration
- [ ] Создать `custom/CMakeLists.txt` на основе `custom-example/CMakeLists.txt`
- [ ] Добавить в CUSTOM_SOURCES:
      - `${CMAKE_CURRENT_SOURCE_DIR}/src/OsdPlugin.cc`
      - `${CMAKE_CURRENT_SOURCE_DIR}/src/OsdPlugin.h`
      - `${CMAKE_CURRENT_SOURCE_DIR}/src/osd-overlay/ServoControlController.cc`
      - `${CMAKE_CURRENT_SOURCE_DIR}/src/osd-overlay/ServoControlController.h`
      - `${CMAKE_CURRENT_SOURCE_DIR}/src/osd-overlay/ServoControlSettings.cc`
      - `${CMAKE_CURRENT_SOURCE_DIR}/src/osd-overlay/ServoControlSettings.h`
- [ ] Добавить CUSTOM_INCLUDE_DIRECTORIES:
      - `${CMAKE_CURRENT_SOURCE_DIR}/src`
      - `${CMAKE_CURRENT_SOURCE_DIR}/src/osd-overlay`
- [ ] Настроить CUSTOM_DEFINITIONS:
      - `QGC_CUSTOM_BUILD`
      - `CUSTOMHEADER="OsdPlugin.h"`
      - `CUSTOMCLASS=OsdPlugin`
- [ ] Проверить `CUSTOM_QT_COMPONENTS`

#### 6.2 Factory Registration
- [ ] Убедиться, что `OsdPlugin` регистрируется через `CUSTOMCLASS`
- [ ] Проверить `CustomOverrideInterceptor` для QML переопределений

### 7. Верификация и тестирование

#### 7.1 Сборка проекта
- [ ] Очистить build директорию
- [ ] Запустить CMake конфигурацию
- [ ] Выполнить полную сборку проекта
- [ ] Проверить отсутствие ошибок линковки

#### 7.2 Функциональное тестирование
- [ ] **Тест 1**: Запуск без подключенного vehicle (проверка null-check)
- [ ] **Тест 2**: Подключение vehicle и проверка появления overlay
- [ ] **Тест 3**: Safety Lock механизм (slider unlock → button activation)
- [ ] **Тест 4**: Отправка MAVLink команд (проверка через MAVLink Inspector)
- [ ] **Тест 5**: Сохранение настроек через Fact System (restart persistence)
- [ ] **Тест 6**: Проверка на ArduPilot и PX4 (firmware compatibility)
- [ ] **Тест 7**: Адаптивность UI на разных разрешениях

#### 7.3 Документация
- [ ] Создать `pdocs/walkthrough.md` с описанием реализации
- [ ] Задокументировать все встреченные ошибки
- [ ] Добавить скриншоты UI
- [ ] Зафиксировать итоговые коммиты в git

#### 7.4 Version Control
- [ ] Создать `.gitignore` для build artifacts в custom/
- [ ] Сделать initial commit после создания структуры
- [ ] Коммиты после каждой фазы с описательными сообщениями
- [ ] Использовать branch для разработки (osd-plugin-dev)
- [ ] Финальный merge в main/master после верификации

---

## 🔄 План действий (последовательность)

1. **Фаза 1: Инфраструктура** (пункты 1-2)
2. **Фаза 2: Backend** (пункт 3)
3. **Фаза 3: Frontend** (пункт 4)
4. **Фаза 4: Ресурсы** (пункт 5)
5. **Фаза 5: Интеграция** (пункт 6)
6. **Фаза 6: Верификация** (пункт 7)

---

## 📝 Примечания из AGENTS.md и Promt.md

### Архитектурные принципы
- **Fact System**: Обязательно использовать для всех параметров
- **Null-check**: Всегда проверять `activeVehicle()` на nullptr
- **Архитектура**: НЕ модифицируем core QGC, только через плагины
- **Размещение файлов**: QGCCorePlugin в корне src/, функционал в подкаталогах

### Стиль кода
- **Naming**: Классы `PascalCase`, методы `camelCase`, приватные поля `_leadingUnderscore`
- **Файлы**: `ClassName.h`, `ClassName.cc`
- **Защитное программирование**: Валидация входных данных, ранние return
- **Логирование**: `QGC_LOGGING_CATEGORY(OsdLog, "qgc.osd")` + `qCDebug(OsdLog)`
- **Брейсы**: Всегда использовать, даже для однострочных if
- **Headers**: `#pragma once`, группировка includes (System→Qt→QGC)

### UI/UX требования
- **Target device**: Tablet (10") - приоритет
- **Colors**: Только через QGCPalette (qgcPal.window, qgcPal.text и т.д.)
- **Sizing**: Только через ScreenTools (no hardcoded pixels)
- **Controls**: Использовать QGC controls (QGCButton, QGCLabel и т.д.)
- **Layouts**: QtQuick.Layouts для адаптивности
- **Themes**: Поддержка light/dark через QGCPalette

### Git workflow
- **Коммиты**: После каждой завершенной фазы
- **Ветки**: Разработка в отдельной ветке
- **.gitignore**: Исключить build artifacts
