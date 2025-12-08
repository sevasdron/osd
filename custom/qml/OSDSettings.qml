import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.ScreenTools
import Custom.OSD 1.0

QGCView {
    id: root
    viewPanel: QGCViewPanel {
        id: panel

        OSDController {
            id: osdController
        }

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: ScreenTools.defaultFontPixelHeight
            spacing: ScreenTools.defaultFontPixelHeight

            QGCLabel {
                text: qsTr("OSD – Servo Control")
                font.pixelSize: ScreenTools.largeFontPixelSize
            }

            QGCLabel {
                text: osdController.connected
                      ? qsTr("Vehicle connected")
                      : qsTr("No active vehicle")
                color: osdController.connected ? qgcPal.text : qgcPal.warningText
            }

            // Немного отступа
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight / 2
            }

            // Пять строк управления сервами
            Repeater {
                model: 5
                delegate: RowLayout {
                    spacing: ScreenTools.defaultFontPixelHeight
                    Layout.fillWidth: true

                    QGCLabel {
                        text: qsTr("Servo %1").arg(index + 1)
                        Layout.preferredWidth: ScreenTools.defaultFontPixelHeight * 6
                    }

                    QGCSlider {
                        id: servoSlider
                        Layout.fillWidth: true
                        from: 1000
                        to: 2000
                        stepSize: 10
                        value: 1500
                        onValueChanged: {
                            // index: 0..4 → серв 1..5
                            osdController.setServo(index + 1, value)
                        }
                    }

                    QGCLabel {
                        text: Math.round(servoSlider.value)
                        Layout.preferredWidth: ScreenTools.defaultFontPixelHeight * 4
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }

            // Кнопка для тестового паттерна
            QGCButton {
                text: qsTr("Test pattern")
                enabled: osdController.connected
                onClicked: osdController.testPattern()
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }
}
