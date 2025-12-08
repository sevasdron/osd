# Создание плагина OSD для QGroundControl

## 🎯 Цель проекта
Создать кастомный плагин **OSD** для QGroundControl с функционалом управления 5 сервоприводами через MAVLink, следуя официальной plugin-based архитектуре QGC.

---

## 📋 Детальный чек-лист

### 1. Подготовительные работы
- [x] Изучить системный промпт проекта (Promt.md)
- [x] Изучить рекомендации AGENTS.md
- [x] Изучить пошаговые инструкции (Шаг 1-6)
- [x] Создать implementation_plan.md
- [x] Проверить наличие иконок в pdocs (i_ready.png, i_none.png)
- [x] Скопировать `custom-example/` в `custom/`

### 2. Инфраструктура плагина
- [x] Создать базовую структуру директорий custom/
  - [x] `custom/src/`
  - [x] `custom/src/osd-overlay/`
  - [x] `custom/qml/`
  - [x] `custom/images/osd/`
- [x] Скопировать `custom-example/CMakeLists.txt` в `custom/`
- [x] Скопировать `custom-example/custom.qrc` в `custom/`

### 3. C++ Backend - CustomOptions

#### 3.1 CustomOptions
- [ ] Создать `custom/src/CustomOptions.h`
  - [ ] Наследование от `QGCOptions`
  - [ ] Объявление метода `flyViewOverlayUrl()` с override
  - [ ] Добавить Q_OBJECT
- [ ] Создать `custom/src/CustomOptions.cc`
  - [ ] Конструктор с вызовом базового класса
  - [ ] Реализация `flyViewOverlayUrl()` → возврат `qrc:/Custom/OSDOverlay.qml`

#### 3.2 CustomPlugin
- [ ] Создать `custom/src/CustomPlugin.h`
  - [ ] Наследование от `QGCCorePlugin`
  - [ ] Объявление методов (options, cleanup, и т.д.)
  - [ ] Приватные поля: `_options`, `_customSettingsList`
- [ ] Создать `custom/src/CustomPlugin.cc`
  - [ ] Конструктор с созданием `CustomOptions`
  - [ ] Добавить `_addSettingsEntry(tr("OSD"), "qrc:/Custom/OSDSettings.qml")`
  - [ ] Регистрация QML типа `OSDController` через `qmlRegisterType`
  - [ ] Реализация метода `options()` → возврат `_options`

#### 3.3 OSDController
- [x] Создать `custom/src/osd-overlay/OSDController.h`
  - [x] Наследование от `QObject`
  - [x] Q_PROPERTY для `connected` (READ connected NOTIFY connectedChanged)
  - [x] Q_INVOKABLE метод `setServo(int index, double pwm)`
  - [x] Q_INVOKABLE метод `testPattern()` (опционально)
  - [x] Приватные методы: `_activeVehicle()`, `_hookActiveVehicleSignals()`
  - [x] Сигнал `connectedChanged()`
- [x] Создать `custom/src/osd-overlay/OSDController.cc`
  - [x] Конструктор с вызовом `_hookActiveVehicleSignals()`
  - [x] Реализация `_hookActiveVehicleSignals()` → подписка на activeVehicleChanged
  - [x] Реализация `_activeVehicle()` → получение через MultiVehicleManager
  - [x] Реализация `connected()` → `_activeVehicle() != nullptr`
  - [x] **Правильные includes**: `QGCApplication.h`, `MultiVehicleManager.h`, `Vehicle.h` (НЕ `QGroundControl.h`!)
  - [x] Реализация `setServo()`:
    - [x] Null-check для vehicle
    - [x] Валидация index (1-5)
    - [x] Валидация pwm (800-2200)
    - [ ] Отправка MAVLink команды `MAV_CMD_DO_SET_SERVO`
  - [x] Добавить логирование через `qDebug`

### 4. QML Frontend - Пользовательский интерфейс

#### 4.1 OSDSettings.qml
- [x] Создать `custom/qml/OSDSettings.qml`
  - [x] Использование `QGCView` + `QGCViewPanel`
  - [x] Создание экземпляра `OSDController`
  - [x] Заголовок "OSD – Servo Control"
  - [x] Отображение статуса подключения
  - [x] `Repeater` с model: 5 для генерации 5 слайдеров
  - [x] `QGCSlider` с диапазоном 1000-2000 для каждого серво
  - [x] Обработчик `onValueChanged` → вызов `osdController.setServo()`
  - [x] Кнопка "Test pattern" (опционально)
  - [x] Использование `QGCPalette` для цветов
  - [x] Использование `ScreenTools` для размеров

#### 4.2 FlyViewCustomLayer.qml
- [x] Создать `custom/qml/FlyViewCustomLayer.qml`
  - [x] Корневой `Item` с `anchors.fill: parent`
  - [x] Создание экземпляра `OSDController`
  - [x] Полупрозрачный `Rectangle` в правом верхнем углу
  - [x] Заголовок "OSD"
  - [x] Отображение статуса подключения
  - [x] Placeholder для будущих индикаторов
  - [x] Использование `QGCPalette` и `ScreenTools`
  - [x] Правильная настройка `QGCToolInsets`

### 5. Ресурсы

#### 5.1 Иконки
- [x] Скопировать `pdocs/i_ready.png` → `custom/images/osd/`
- [x] Скопировать `pdocs/i_none.png` → `custom/images/osd/`
- [ ] Создать `custom/images/osd/osd_icon.svg` (опционально)

#### 5.2 QML Ресурсы (custom.qrc)
- [x] Открыть `custom/custom.qrc`
- [x] Добавить в секцию `<qresource prefix="/Custom">`:
  - [x] `<file alias="OSDSettings.qml">qml/OSDSettings.qml</file>`
  - [x] `<file alias="osd/i_ready.png">images/osd/i_ready.png</file>`
  - [x] `<file alias="osd/i_none.png">images/osd/i_none.png</file>`
- [x] Обновить путь к `FlyViewCustomLayer.qml` → `qml/FlyViewCustomLayer.qml`

### 6. Интеграция в QGC

#### 6.1 CMake Integration
- [x] Открыть `custom/CMakeLists.txt`
- [x] Добавить в `CUSTOM_SOURCES`:
  - [x] `${CMAKE_CURRENT_SOURCE_DIR}/src/CustomPlugin.cc`
  - [x] `${CMAKE_CURRENT_SOURCE_DIR}/src/CustomPlugin.h`
  - [ ] `${CMAKE_CURRENT_SOURCE_DIR}/src/CustomOptions.cc`
  - [ ] `${CMAKE_CURRENT_SOURCE_DIR}/src/CustomOptions.h`
  - [x] `${CMAKE_CURRENT_SOURCE_DIR}/src/osd-overlay/OSDController.cc`
  - [x] `${CMAKE_CURRENT_SOURCE_DIR}/src/osd-overlay/OSDController.h`
- [x] Добавить в `CUSTOM_INCLUDE_DIRECTORIES`:
  - [x] `${CMAKE_CURRENT_SOURCE_DIR}/src`
  - [x] `${CMAKE_CURRENT_SOURCE_DIR}/src/osd-overlay`
- [ ] Проверить `CUSTOM_DEFINITIONS`:
  - [ ] `QGC_CUSTOM_BUILD`
  - [ ] `CUSTOMHEADER="CustomPlugin.h"`
  - [ ] `CUSTOMCLASS=CustomPlugin`
- [x] Проверить подключение `custom.qrc` в `CUSTOM_RESOURCES`

#### 6.2 CustomPlugin Integration
- [x] Добавить include для `OSDController` в `CustomPlugin.cc`
- [x] Зарегистрировать `OSDController` через `qmlRegisterType`
- [x] Добавить `_addSettingsEntry(tr("OSD"), "qrc:/Custom/OSDSettings.qml")`

### 7. Верификация и тестирование

#### 7.1 Сборка проекта
- [ ] Очистить build директорию
- [ ] Запустить CMake конфигурацию с custom
- [ ] Выполнить полную сборку проекта
- [ ] Проверить отсутствие ошибок компиляции и линковки

#### 7.2 Функциональное тестирование
- [ ] **Тест 1**: Запуск без подключенного vehicle (проверка null-check)
- [ ] **Тест 2**: Подключение vehicle и проверка появления overlay
- [ ] **Тест 3**: Отображение вкладки OSD в Application Settings
- [ ] **Тест 4**: Работа слайдеров в OSDSettings
- [ ] **Тест 5**: Отправка MAVLink команд (проверка через MAVLink Inspector)
- [ ] **Тест 6**: Адаптивность UI на разных разрешениях

#### 7.3 Документация
- [ ] Создать `pdocs/walkthrough.md` с описанием реализации
- [ ] Добавить скриншоты UI
- [ ] Задокументировать встреченные проблемы

---

## 🔄 Текущий статус

**Фаза**: Планирование  
**Прогресс**: 10%  
**Следующий шаг**: Копирование custom-example → custom
