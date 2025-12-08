# План реализации кастомного плагина OSD для QGroundControl

## Обзор проекта

Цель: создать кастомный плагин **OSD** для QGroundControl с функционалом управления 5 сервоприводами через MAVLink, следуя официальной plugin-based архитектуре QGC.

### Ключевые компоненты

1. **CustomOptions** - подключение OSD-оверлея в Fly View
2. **CustomPlugin** - добавление страницы настроек в Application Settings
3. **OSDController** - C++ контроллер для управления сервоприводами
4. **OSDSettings.qml** - страница настроек в Application Settings
5. **OSDOverlay.qml** - оверлей в Fly View
6. **Ресурсы** - иконки и QML в custom.qrc
7. **CMake интеграция** - подключение всех компонентов к сборке

### Архитектурные принципы

- Использование официальной plugin architecture QGC
- Все изменения только в директории `custom/`
- Использование Fact System для параметров
- Защитное программирование (null-check для activeVehicle)
- Следование QGC coding style

## Предварительные требования

> [!IMPORTANT]
> Необходимо проверить версию QGC (master/v5.x, Qt 6.10.x) и наличие директории `custom-example`

## Предложенные изменения

### Этап 1: Подготовка инфраструктуры

#### [NEW] custom directory
Создание директории `custom/` на основе `custom-example/`:
- Копирование структуры из `custom-example/`
- Подготовка базовых файлов (CMakeLists.txt, custom.qrc)
- Создание директорий `src/`, `src/osd-overlay/`, `qml/`, `images/osd/`

---

### Этап 2: C++ Backend

#### [NEW] [CustomOptions.h](file:///home/ai/Project/osd/custom/src/CustomOptions.h)
Создание класса CustomOptions для подключения overlay в Fly View:
- Наследование от `QGCOptions`
- Переопределение метода `flyViewOverlayUrl()` 
- Возврат URL к `qrc:/Custom/OSDOverlay.qml`

#### [NEW] [CustomOptions.cc](file:///home/ai/Project/osd/custom/src/CustomOptions.cc)
Реализация CustomOptions:
- Конструктор с вызовом базового класса
- Реализация `flyViewOverlayUrl()` с возвратом пути к OSDOverlay.qml

#### [MODIFY] [CustomPlugin.h](file:///home/ai/Project/osd/custom/src/CustomPlugin.h)
Модификация CustomPlugin (если создаётся новый):
- Добавление приватного метода `_addSettingsEntry()`
- Добавление поля `_options` типа `CustomOptions*`
- Добавление поля `_customSettingsList` типа `QVariantList`

#### [MODIFY] [CustomPlugin.cc](file:///home/ai/Project/osd/custom/src/CustomPlugin.cc)
Модификация реализации CustomPlugin:
- Создание экземпляра `CustomOptions` в конструкторе
- Добавление вызова `_addSettingsEntry(tr("OSD"), "qrc:/Custom/OSDSettings.qml", "qrc:/Custom/osd/osd_icon.svg")`
- Регистрация QML типа `OSDController` через `qmlRegisterType`

---

#### [NEW] [OSDController.h](file:///home/ai/Project/osd/custom/src/osd-overlay/OSDController.h)
Создание C++ контроллера для управления сервоприводами:
- Наследование от `QObject`
- Q_PROPERTY для `connected` (проверка наличия activeVehicle)
- Q_INVOKABLE метод `setServo(int index, double pwm)`
- Q_INVOKABLE метод `testPattern()` (опционально)
- Приватные методы `_activeVehicle()` и `_hookActiveVehicleSignals()`
- Сигнал `connectedChanged()`

#### [NEW] [OSDController.cc](file:///home/ai/Project/osd/custom/src/osd-overlay/OSDController.cc)
Реализация OSDController:
- Конструктор с подпиской на сигналы MultiVehicleManager
- Реализация `_activeVehicle()` с получением активного vehicle
- Реализация `connected()` с null-check
- Реализация `setServo()` с отправкой MAVLink команды `MAV_CMD_DO_SET_SERVO`
- Валидация входных данных (index: 1-5, pwm: 800-2200)
- Логирование через `QGC_LOGGING_CATEGORY`

---

### Этап 3: QML Frontend

#### [NEW] [OSDSettings.qml](file:///home/ai/Project/osd/custom/qml/OSDSettings.qml)
Создание страницы настроек OSD в Application Settings:
- Использование `QGCView` + `QGCViewPanel`
- Создание экземпляра `OSDController`
- Отображение статуса подключения
- 5 слайдеров для управления сервоприводами (1000-2000 мкс)
- Использование `Repeater` для генерации UI
- Кнопка "Test pattern"
- Использование `QGCPalette` для цветов
- Использование `ScreenTools` для sizing

#### [NEW] [OSDOverlay.qml](file:///home/ai/Project/osd/custom/qml/OSDOverlay.qml)
Создание оверлея для Fly View:
- Корневой `Item` с `anchors.fill: parent`
- Создание экземпляра `OSDController`
- Полупрозрачная панель в правом верхнем углу
- Отображение статуса подключения
- Использование `QGCPalette` и `ScreenTools`
- Placeholder для будущих индикаторов

---

### Этап 4: Ресурсы

#### [MODIFY] [custom.qrc](file:///home/ai/Project/osd/custom/custom.qrc)
Добавление ресурсов в custom.qrc:
- Добавление `OSDSettings.qml` с alias `OSDSettings.qml`
- Добавление `OSDOverlay.qml` с alias `OSDOverlay.qml`
- Добавление `osd_icon.svg` с alias `osd/osd_icon.svg`
- Prefix: `/Custom`

#### [NEW] icons
Копирование иконок из pdocs:
- `i_ready.png` → `custom/images/osd/i_ready.png`
- `i_none.png` → `custom/images/osd/i_none.png`
- Создание `osd_icon.svg` (опционально)

---

### Этап 5: CMake интеграция

#### [MODIFY] [CMakeLists.txt](file:///home/ai/Project/osd/custom/CMakeLists.txt)
Модификация CMakeLists.txt:
- Добавление `src/CustomPlugin.cc` и `src/CustomPlugin.h` в `CUSTOM_SOURCES`
- Добавление `src/CustomOptions.cc` и `src/CustomOptions.h` в `CUSTOM_SOURCES`
- Добавление `src/osd-overlay/OSDController.cc` и `.h` в `CUSTOM_SOURCES`
- Добавление `src` и `src/osd-overlay` в `CUSTOM_INCLUDE_DIRECTORIES`
- Установка `CUSTOM_DEFINITIONS`: `QGC_CUSTOM_BUILD`, `CUSTOMHEADER="CustomPlugin.h"`, `CUSTOMCLASS=CustomPlugin`
- Проверка подключения `custom.qrc` в `CUSTOM_RESOURCES`

---

### Этап 6: Реализация MAVLink команд

> [!WARNING]
> Необходимо уточнить сигнатуру метода `Vehicle::sendMavCommand()` в вашей версии QGC

В `OSDController::setServo()` реализовать отправку MAVLink команды:
```cpp
v->sendMavCommand(
    MAV_COMP_ID_AUTOPILOT1,
    MAV_CMD_DO_SET_SERVO,
    true,              // showError
    index,             // param1: servo number
    pwm,               // param2: PWM value
    0, 0, 0, 0, 0      // остальные параметры
);
```

## План верификации

### Сборка проекта
1. Очистка build директории
2. CMake конфигурация с параметром custom
3. Компиляция проекта
4. Проверка отсутствия ошибок линковки

### Функциональное тестирование
1. **Тест без vehicle**: проверка null-check
2. **Тест с vehicle**: проверка появления overlay
3. **Тест Application Settings**: проверка вкладки OSD
4. **Тест MAVLink**: проверка отправки команд через MAVLink Inspector
5. **Тест UI**: адаптивность на разных разрешениях

## Порядок выполнения

1. ✅ Анализ требований и создание плана
2. ⏳ Копирование custom-example → custom
3. ⏳ Создание CustomOptions (.h/.cc)
4. ⏳ Модификация CustomPlugin
5. ⏳ Создание OSDController (.h/.cc)
6. ⏳ Создание QML файлов (OSDSettings.qml, OSDOverlay.qml)
7. ⏳ Подготовка ресурсов (иконки, custom.qrc)
8. ⏳ CMake интеграция
9. ⏳ Сборка и верификация

## Вопросы для уточнения

1. Нужно ли создавать директорию `custom/` прямо сейчас или вы хотите сначала одобрить план?
2. Какая версия QGC используется (master/v5.x)?
3. Нужна ли иконка `osd_icon.svg` или можно временно использовать существующую?
4. Требуется ли реализация `testPattern()` или это опционально?
