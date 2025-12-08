import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import Custom.OSD 1.0

// Custom overlay for Fly View - переопределение FlyViewCustomLayer.qml
Item {
    id: _root

    property var parentToolInsets
    property var totalToolInsets:   _toolInsets
    property var mapControl

    QGCPalette { id: qgcPal }

    OSDController {
        id: osdController
    }

    // Небольшая панель в правом верхнем углу
    Rectangle {
        id: panel
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 10
        width: 200
        height: layout.height + 20
        radius: 5
        color: qgcPal.window
        border.color: qgcPal.text
        border.width: 1
        opacity: 0.85

        ColumnLayout {
            id: layout
            anchors.margins: 10
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 5

            QGCLabel {
                text: qsTr("OSD")
                font.pixelSize: 18
                font.bold: true
            }

            QGCLabel {
                text: osdController.connected
                      ? qsTr("Vehicle connected")
                      : qsTr("No active vehicle")
                color: osdController.connected
                       ? qgcPal.text
                       : qgcPal.warningText
                font.pixelSize: 12
            }

            // Здесь можно потом добавить любые индикаторы (серво-позиции, режимы и т.п.)
            QGCLabel {
                text: qsTr("Overlay active")
                font.pixelSize: 14
                visible: osdController.connected
            }
        }
    }

    // Pass through parent insets
    QGCToolInsets {
        id:                     _toolInsets
        leftEdgeTopInset:       parentToolInsets.leftEdgeTopInset
        leftEdgeCenterInset:    parentToolInsets.leftEdgeCenterInset
        leftEdgeBottomInset:    parentToolInsets.leftEdgeBottomInset
        rightEdgeTopInset:      parentToolInsets.rightEdgeTopInset + panel.width + 10
        rightEdgeCenterInset:   parentToolInsets.rightEdgeCenterInset
        rightEdgeBottomInset:   parentToolInsets.rightEdgeBottomInset
        topEdgeLeftInset:       parentToolInsets.topEdgeLeftInset
        topEdgeCenterInset:     parentToolInsets.topEdgeCenterInset
        topEdgeRightInset:      parentToolInsets.topEdgeRightInset + panel.height + 10
        bottomEdgeLeftInset:    parentToolInsets.bottomEdgeLeftInset
        bottomEdgeCenterInset:  parentToolInsets.bottomEdgeCenterInset
        bottomEdgeRightInset:   parentToolInsets.bottomEdgeRightInset
    }
}
