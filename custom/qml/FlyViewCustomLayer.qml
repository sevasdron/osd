/**
 * FlyViewCustomLayer.qml
 * 
 * Кастомный слой для Fly View с динамическими кнопками управления сервоприводами
 */

import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls

import Custom.OSD 1.0

Item {
    id: _root
    
    // Передаваемые свойства от QGC
    property var parentToolInsets
    property var mapControl
    
    // Экспортируемые insets обратно в QGC
    property var totalToolInsets: _toolInsets
    
    // Палитра
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    
    // OSD контроллер (QML singleton instance)

    
    // Компонент ServoButton
    Component {
        id: servoButtonComponent
        
        Rectangle {
            id: root
            
            property int servoIndex: -1
            property string label: ""
            property string iconSource: ""
            
            signal clicked()
            
            width: 60
            height: 60
            radius: 5
            color: qgcPal.window
            border.color: qgcPal.text
            border.width: 1
            
            Image {
                anchors.fill: parent
                anchors.margins: 5
                source: root.iconSource
                fillMode: Image.PreserveAspectFit
                smooth: true
            }
            
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.clicked()
                onEntered: root.border.width = 2
                onExited: root.border.width = 1
            }
            
            QGCLabel {
                anchors.top: parent.bottom
                anchors.topMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.label
                font.pixelSize: 10
                visible: root.label !== ""
                
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -2
                    color: qgcPal.window
                    opacity: 0.8
                    radius: 2
                    z: -1
                }
            }
            
            // Обновление иконки при изменении состояния
            Connections {
                target: osdController
                function onVisibleServosChanged() {
                    // Обновляем иконку если это наш серво
                    var servos = osdController.visibleServos
                    for (var i = 0; i < servos.length; i++) {
                        if (servos[i].index === root.servoIndex) {
                            root.iconSource = servos[i].currentState ? servos[i].iconUsed : servos[i].iconReady
                            break
                        }
                    }
                }
            }
        }
    }
    
    // ============================================================================
    // Вертикальная панель кнопок слева
    // ============================================================================
    
    Column {
        id: buttonPanel
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.3  // 30% от верха
        anchors.leftMargin: 10
        spacing: 10
        
        // ========================================================================
        // Кнопка Safety Lock (если включена в настройках)
        // ========================================================================
        
        Rectangle {
            id: safetyLockButton
            width: 60
            height: 60
            radius: 5
            color: qgcPal.window
            border.color: osdController.safetyLockActive ? "green" : "red"
            border.width: 2
            visible: osdController ? osdController.safetyLockEnabled : false
            
            // Debug
            Connections {
                target: osdController
                function onSafetyLockEnabledChanged() {
                    console.log("Safety lock enabled changed to:", osdController.safetyLockEnabled)
                }
            }
            
            // Иконка замка
            Image {
                anchors.fill: parent
                anchors.margins: 5
                source: osdController.safetyLockActive 
                        ? "qrc:/Custom/osd/lock_open.png" 
                        : "qrc:/Custom/osd/lock_closed.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }
            
            // Обработка клика
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: osdController.toggleSafetyLock()
                
                // Визуальная индикация
                onEntered: parent.border.width = 3
                onExited: parent.border.width = 2
            }
            
            // Label статуса
            QGCLabel {
                anchors.top: parent.bottom
                anchors.topMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                text: osdController.safetyLockActive ? qsTr("READY") : qsTr("SAFE")
                font.pixelSize: 10
                color: osdController.safetyLockActive ? "green" : "red"
                font.bold: true
                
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
        
        // ========================================================================
        // Кнопки сервоприводов (используем компонент ServoButton)
        // Если Safety Lock ВЫКЛЮЧЕН (в настройках) -> показываем всегда
        // Если Safety Lock ВКЛЮЧЕН (в настройках) -> показываем только если РАЗБЛОКИРОВАНО (active)
        // ========================================================================
        
        Repeater {
            id: servoRepeater
            model: osdController ? osdController.visibleServos : []
            
            delegate: Loader { // Используем Loader чтобы не создавать лишние объекты если скрыто
                active: !osdController.safetyLockEnabled || osdController.safetyLockActive
                sourceComponent: servoButtonComponent
                
                // Передаем свойства в загруженный компонент
                onLoaded: {
                    item.servoIndex = modelData.index
                    item.label = modelData.label
                    item.iconSource = modelData.currentState ? modelData.iconUsed : modelData.iconReady
                    item.clicked.connect(function() {
                        osdController.toggleServo(modelData.index)
                    })
                }
                
                // Обновляем свойства при изменении модели
                Binding { target: item; property: "label"; value: modelData.label; when: item }
                Binding { target: item; property: "iconSource"; value: modelData.currentState ? modelData.iconUsed : modelData.iconReady; when: item }
            }
        }
    }
    
    // ============================================================================
    // QGCToolInsets - резервирование пространства для других элементов QGC
    // ============================================================================
    
    QGCToolInsets {
        id: _toolInsets
        
        // Резервируем место слева по центру (наша панель кнопок)
        leftEdgeTopInset:       parentToolInsets.leftEdgeTopInset
        leftEdgeCenterInset:    parentToolInsets.leftEdgeCenterInset + 80  // 60px кнопки + 20px отступы
        leftEdgeBottomInset:    parentToolInsets.leftEdgeBottomInset
        
        // Остальные инсеты передаём без изменений
        rightEdgeTopInset:      parentToolInsets.rightEdgeTopInset
        rightEdgeCenterInset:   parentToolInsets.rightEdgeCenterInset
        rightEdgeBottomInset:   parentToolInsets.rightEdgeBottomInset
        topEdgeLeftInset:       parentToolInsets.topEdgeLeftInset
        topEdgeCenterInset:     parentToolInsets.topEdgeCenterInset
        topEdgeRightInset:      parentToolInsets.topEdgeRightInset
        bottomEdgeLeftInset:    parentToolInsets.bottomEdgeLeftInset
        bottomEdgeCenterInset:  parentToolInsets.bottomEdgeCenterInset
        bottomEdgeRightInset:   parentToolInsets.bottomEdgeRightInset
    }
}
