/**
 * ServoButton.qml
 * 
 * Переиспользуемый компонент кнопки сервопривода для OSD плагина
 */

import QtQuick
import QGroundControl.Controls

Rectangle {
    id: root
    
    // Public properties
    property int servoIndex: -1
    property string label: ""
    property string iconSource: ""
    property bool isActive: false
    
    signal clicked()
    
    // Размеры
    width: 60
    height: 60
    radius: 5
    
    // Палитра
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    
    // Стиль
    color: qgcPal.window
    border.color: qgcPal.text
    border.width: 1
    
    // Иконка
    Image {
        id: icon
        anchors.fill: parent
        anchors.margins: 5
        source: root.iconSource
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
    
    // Обработка кликов
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        
        onClicked: root.clicked()
        
        // Визуальная индикация наведения
        onEntered: root.border.width = 2
        onExited: root.border.width = 1
    }
    
    // Tooltip с label
    QGCLabel {
        id: tooltip
        anchors.top: parent.bottom
        anchors.topMargin: 2
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label
        font.pixelSize: 10
        visible: root.label !== ""
        
        // Фон для читаемости
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            color: qgcPal.window
            opacity: 0.8
            radius: 2
            z: -1
        }
    }
}
