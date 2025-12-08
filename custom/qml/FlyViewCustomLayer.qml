import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.ScreenTools
import Custom.OSD 1.0

// Custom overlay for Fly View - переопределение FlyViewCustomLayer.qml
Item {
    id: _root

    property var parentToolInsets
    property var totalToolInsets:   _toolInsets
    property var mapControl

    OSDController {
        id: osdController
    }

    // Небольшая панель в правом верхнем углу
    Rectangle {
        id: panel
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: ScreenTools.defaultFontPixelHeight
        width: ScreenTools.defaultFontPixelHeight * 12
        height: layout.height + ScreenTools.defaultFontPixelHeight * 2
        radius: ScreenTools.defaultFontPixelHeight * 0.5
        color: qgcPal.window
        border.color: qgcPal.text
        border.width: 1
        opacity: 0.85

        ColumnLayout {
            id: layout
            anchors.margins: ScreenTools.defaultFontPixelHeight
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: ScreenTools.defaultFontPixelHeight / 2

            QGCLabel {
                text: qsTr("OSD")
                font.pixelSize: ScreenTools.largeFontPixelSize
                font.bold: true
            }

            QGCLabel {
                text: osdController.connected
                      ? qsTr("Vehicle connected")
                      : qsTr("No active vehicle")
                color: osdController.connected
                       ? qgcPal.text
                       : qgcPal.warningText
                font.pixelSize: ScreenTools.smallFontPixelSize
            }

            // Здесь можно потом добавить любые индикаторы (серво-позиции, режимы и т.п.)
            QGCLabel {
                text: qsTr("Overlay active")
                font.pixelSize: ScreenTools.defaultFontPixelSize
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
        rightEdgeTopInset:      parentToolInsets.rightEdgeTopInset + panel.width + ScreenTools.defaultFontPixelHeight
        rightEdgeCenterInset:   parentToolInsets.rightEdgeCenterInset
        rightEdgeBottomInset:   parentToolInsets.rightEdgeBottomInset
        topEdgeLeftInset:       parentToolInsets.topEdgeLeftInset
        topEdgeCenterInset:     parentToolInsets.topEdgeCenterInset
        topEdgeRightInset:      parentToolInsets.topEdgeRightInset + panel.height + ScreenTools.defaultFontPixelHeight
        bottomEdgeLeftInset:    parentToolInsets.bottomEdgeLeftInset
        bottomEdgeCenterInset:  parentToolInsets.bottomEdgeCenterInset
        bottomEdgeRightInset:   parentToolInsets.bottomEdgeRightInset
    }
}
