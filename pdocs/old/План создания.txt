Ниже — план, разбитый по файлам и точкам регистрации.
0. Исходные допущения
Буду исходить из того, что:
ты уже скопировал custom_example → custom/ и сборка custom-плагина в целом работает;
QGC ветка — актуальная (master/v5, Qt 6, CMake);
всё новое OSD-добро кладём в:
C++: custom/src/osd-overlay/
QML: custom/qml/
ресурсы: custom/custom.qrc (или аналогичный qrc из примера).
Если чего-то из этого ещё нет — просто добавишь по ходу.

1. Общая архитектура OSD-плагина
Твоя цель разбивается на три части:
Application Settings → вкладка “OSD”
Реализуется через QGCCorePlugin (твоя CustomPlugin) + QML-страницу настроек.
OSD-оверлей в Fly View
Реализуется через QGCOptions (твоя CustomOptions) → flyViewOverlayUrl → QML.
Логика управления сервами по MAVLink (5 каналов)
Реализуется в отдельном C++-контроллере (например, OSDController), который:
получает activeVehicle;
отправляет MAVLink-команды (через Vehicle::sendMavCommand() или аналог).

2. Структура каталогов для плагина
Предлагаемая структура внутри custom/:
custom/
  src/
    CustomPlugin.h
    CustomPlugin.cc
    CustomOptions.h
    CustomOptions.cc
    osd-overlay/
      OSDController.h
      OSDController.cc
  qml/
    OSDSettings.qml        # страница в Application Settings
    OSDOverlay.qml         # оверлей в Fly View
  resources/
    custom.qrc             # или custom_resources.qrc – зависит от примера
  images/
    osd/
      osd_icon.svg         # иконка для вкладки OSD в Application Settings
Дальше — по файлам.

3. C++: CustomOptions — регистрация оверлея
Файл: custom/src/CustomOptions.h/.cc
Задача: указать QML-файл оверлея для Fly View.
В CustomOptions.h (наследник QGCOptions):
#pragma once
#include "QGCOptions.h"
class CustomOptions : public QGCOptions {
    Q_OBJECT
    QML_ELEMENT   // чтоб можно было использовать в QML при необходимости
public:
    explicit CustomOptions(QObject* parent = nullptr);
    // Переопределяем URL оверлея для Fly View
    QUrl flyViewOverlay() const override;
};
В CustomOptions.cc:
#include "CustomOptions.h"
CustomOptions::CustomOptions(QObject* parent)
    : QGCOptions(parent)
{
}
QUrl CustomOptions::flyViewOverlay() const
{
    // QML-файл оверлея из наших ресурсов
    return QUrl(QStringLiteral("qrc:/Custom/OSDOverlay.qml"));
}
Убедиться, что CustomOptions уже подключён в custom-плагине (в примере это делается в CustomPlugin / через QML контекст). Если нет — в CustomPlugin нужно возвращать экземпляр CustomOptions при запросе опций (есть соответствующий виртуальный метод у QGCCorePlugin).

4. C++: CustomPlugin — вкладка OSD в Application Settings
Файл: custom/src/CustomPlugin.h/.cc
Задача: добавить новую страницу в Application Settings → “OSD”.
У QGCCorePlugin есть API для описания страниц настроек (структуры типа Settings / SettingsPage, зависят от версии). В custom_example обычно есть пример добавления кастомной страницы — тебе нужно:
Найти в CustomPlugin метод, который возвращает список страниц настроек (что-то вроде QList<Settings> settingsPages() / QQmlListProperty<QObject> settingsPages() — зависит от ветки).
В этом методе добавить новый элемент:
Концептуально (псевдокод):
void CustomPlugin::_insertOSDSettingsPage()
{
    // Имя и иконка для меню Application Settings
    Settings osdSettings;
    osdSettings.name = tr("OSD");
    osdSettings.settingsGroup = QStringLiteral("OSD");
    osdSettings.icon = QStringLiteral("qrc:/Custom/osd/osd_icon.svg");
    osdSettings.source = QUrl(QStringLiteral("qrc:/Custom/OSDSettings.qml"));
    _settingsList.append(osdSettings);
}
И вызвать _insertOSDSettingsPage() из конструктора CustomPlugin или из метода, который инициализирует _settingsList.
Важно: source должен указывать на наш QML-файл:
qrc:/Custom/OSDSettings.qml — ресурс из нашего custom.qrc.
Если в твоей версии QGC структура другая (например, используются QmlComponentInfo и QList<QmlComponentInfo*>), идея та же: добавить новый элемент с name "OSD" и url "qrc:/Custom/OSDSettings.qml".

5. C++: OSDController — логика сервоприводов
Файлы:
custom/src/osd-overlay/OSDController.h
custom/src/osd-overlay/OSDController.cc
Задача: предоставить QML простой интерфейс для управления 5 сервами.
Заголовок:
#pragma once
#include <QObject>
#include <QVariant>
class Vehicle;  // вперёд объявление, реальный include в .cc
class OSDController : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool connected READ connected NOTIFY connectedChanged)
public:
    explicit OSDController(QObject* parent = nullptr);
    bool connected() const;
    // Управление отдельным сервом
    Q_INVOKABLE void setServo(int index, double pwm);
    // Пример: тестовая последовательность
    Q_INVOKABLE void testPattern();
signals:
    void connectedChanged();
private:
    Vehicle* _activeVehicle() const;
};
Реализация (скелет):
#include "OSDController.h"
#include "QGroundControl.h"
#include "MultiVehicleManager.h"
#include "Vehicle.h"
OSDController::OSDController(QObject* parent)
    : QObject(parent)
{
}
Vehicle* OSDController::_activeVehicle() const
{
    auto* mgr = qgcApp()->toolbox()->multiVehicleManager();
    return mgr ? mgr->activeVehicle() : nullptr;
}
bool OSDController::connected() const
{
    return _activeVehicle() != nullptr;
}
void OSDController::setServo(int index, double pwm)
{
    Vehicle* v = _activeVehicle();
    if (!v) {
        return;
    }
    // TODO: здесь отправка MAVLink-команды, например:
    // v->sendMavCommand(
    //     MAV_COMP_ID_AUTOPILOT1,
    //     MAV_CMD_DO_SET_SERVO,
    //     true /*showError*/,
    //     index, pwm,
    //     0, 0, 0, 0, 0);
    // Реальная реализация зависит от того, какую именно команду ты выберешь.
}
void OSDController::testPattern()
{
    // TODO: простой пример "пробежки" по 5 сервам
}
Регистрация OSDController для QML
Вариант 1 (рекомендуемый): через QML_ELEMENT и отдельный QML-import модуля.
Вариант 2 (попроще): зарегистрировать класс из CustomPlugin:
В CustomPlugin в инициализации QML-движка:
#include <QQmlEngine>
#include "OSDController.h"
void CustomPlugin::registerTypes(QQmlEngine* engine)
{
    // ...
    qmlRegisterType<OSDController>("Custom.OSD", 1, 0, "OSDController");
}
Тогда в QML можно будет делать:
import Custom.OSD 1.0
OSDController {
    id: osdController
}
Конкретный способ регистрации зависит от того, как в твоём custom_example уже регистрируют свои типы — лучше придерживаться точно такого же паттерна.

6. QML: страница настроек OSD (Application Settings)
Файл: custom/qml/OSDSettings.qml
URL ресурса: qrc:/Custom/OSDSettings.qml
Минимальный скелет (по стилю QGC):
import QtQuick
import QtQuick.Layouts
import QGroundControl               // глобальный объект QGroundControl
import QGroundControl.Controls
import QGroundControl.ScreenTools
import Custom.OSD 1.0               // наш контроллер
QGCView {
    id: root
    viewPanel: QGCViewPanel {
        id: panel
        OSDController {
            id: osdController
        }
        ColumnLayout {
            anchors.fill: parent
            spacing: ScreenTools.defaultFontPixelHeight
            QGCLabel {
                text: qsTr("OSD – Servo Control")
                font.pixelSize: ScreenTools.largeFontPixelSize
            }
            QGCLabel {
                text: osdController.connected
                      ? qsTr("Vehicle connected")
                      : qsTr("No active vehicle")
            }
            // Пример: 5 слайдеров под 5 серв
            Repeater {
                model: 5
                delegate: RowLayout {
                    spacing: ScreenTools.defaultFontPixelHeight
                    QGCLabel {
                        text: qsTr("Servo %1").arg(index + 1)
                    }
                    QGCSlider {
                        id: servoSlider
                        from: 1000
                        to: 2000
                        onValueChanged: {
                            osdController.setServo(index + 1, value)
                        }
                    }
                }
            }
        }
    }
}
Это просто пример структуры: QGCView + QGCViewPanel + OSDController.

7. QML: OSDOverlay — оверлей в Fly View
Файл: custom/qml/OSDOverlay.qml
URL ресурса: qrc:/Custom/OSDOverlay.qml
(мы сослались на него в CustomOptions::flyViewOverlay())
Скелет:
import QtQuick
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
import QGroundControl.ScreenTools
import Custom.OSD 1.0
Item {
    id: root
    anchors.fill: parent
    OSDController {
        id: osdController
    }
    // Пример: простая панель в правом верхнем углу
    Rectangle {
        id: panel
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: ScreenTools.defaultFontPixelHeight
        radius: ScreenTools.defaultFontPixelHeight * 0.5
        color: qgcPal.window
        border.color: qgcPal.text
        opacity: 0.8
        ColumnLayout {
            anchors.margins: ScreenTools.defaultFontPixelHeight
            anchors.fill: parent
            spacing: ScreenTools.defaultFontPixelHeight / 2
            QGCLabel {
                text: qsTr("OSD")
                font.pixelSize: ScreenTools.largeFontPixelSize
            }
            QGCLabel {
                text: osdController.connected
                      ? qsTr("Vehicle connected")
                      : qsTr("No active vehicle")
            }
            // здесь потом можно добавить вывод текущих позиций серв и прочего
        }
    }
}

8. Ресурсы: custom.qrc и иконка
Файл: custom/resources/custom.qrc (имя зависит от примера)
Добавить:
<RCC>
  <qresource prefix="/Custom">
    <file alias="OSDSettings.qml">../qml/OSDSettings.qml</file>
    <file alias="OSDOverlay.qml">../qml/OSDOverlay.qml</file>
    <file alias="osd/osd_icon.svg">../images/osd/osd_icon.svg</file>
  </qresource>
</RCC>
Важно:
prefix="/Custom" — чтобы ресурсный интерцептор (из CustomPlugin) мог переопределять QML/иконки;
alias совпадает с путём, который ты используешь в QUrl("qrc:/Custom/...").

9. CMake: подключить новые файлы
В custom/CMakeLists.txt (или custom/custom.cmake, как у тебя):
Добавить новые .cc / .h:
set(CUSTOM_SOURCES
    src/CustomPlugin.cc
    src/CustomOptions.cc
    src/osd-overlay/OSDController.cc
)
set(CUSTOM_HEADERS
    src/CustomPlugin.h
    src/CustomOptions.h
    src/osd-overlay/OSDController.h
)
Добавить ресурс:
qt_add_resources(custom_resources
    PREFIX "/"
    FILES
        resources/custom.qrc
)
Включить всё это в таргет custom-плагина (см. как это сделано в custom_example и повтори схему).

10. Что дальше
После того как структура и регистрация поднимутся:
В Application Settings появится вкладка OSD, подхватывающая OSDSettings.qml.
В Fly View поверх карты/видео появится OSDOverlay.qml.
Оба QML-компонента будут использовать один и тот же OSDController, который ты уже сможешь наполнять конкретной логикой MAVLink.