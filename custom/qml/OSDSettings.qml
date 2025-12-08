/**
 * OSDSettings.qml
 * 
 * Страница настроек OSD плагина в Application Settings
 * Включает три вкладки:
 * 1. General - Safety Lock настройки
 * 2. Servo Configuration - управление сервоприводами
 * 3. Icon Manager - управление иконками
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls

import Custom.OSD 1.0

Item {
    anchors.fill: parent
    
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    OSDController { id: osdController }
    
    // Заглушка для ScreenTools (используем фиксированные значения)
    QtObject {
        id: screenTools
        readonly property real defaultFontPixelWidth: 10
        readonly property real defaultFontPixelHeight: 20
        readonly property real mediumFontPointSize: 12
        readonly property real smallFontPointSize: 10
    }
    
    // ============================================================================
    // TabBar для переключения между вкладками
    // ============================================================================
    
    SettingsGroupLayout {
        TabBar {
            id: tabBar
            Layout.fillWidth: true
            
            TabButton {
                text: qsTr("General")
                width: implicitWidth
            }
            
            TabButton {
                text: qsTr("Servo Configuration")
                width: implicitWidth
            }
            
            TabButton {
                text: qsTr("Icon Manager")
                width: implicitWidth
            }
        }
        
        // ========================================================================
        // StackLayout - контент вкладок
        // ========================================================================
        
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: tabBar.currentIndex
            
            // ====================================================================
            // Tab 1: General Settings
            // ====================================================================
            
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: screenTools.defaultFontPixelWidth
                    spacing: screenTools.defaultFontPixelHeight
                    
                    QGCLabel {
                        text: qsTr("Safety Lock Settings")
                        font.pointSize: screenTools.mediumFontPointSize
                        font.bold: true
                    }
                    
                    RowLayout {
                        spacing: screenTools.defaultFontPixelWidth
                        
                        QGCCheckBox {
                            id: safetyLockCheckbox
                            text: qsTr("Enable Safety Lock")
                            checked: osdController.safetyLockEnabled
                            
                            onClicked: {
                                // TODO: setSafetyLockEnabled через settingsManager
                                console.log("Safety lock:", checked)
                            }
                        }
                        
                        Item { Layout.fillWidth: true }
                    }
                    
                    QGCLabel {
                        text: qsTr("When enabled, servo buttons will be hidden until the lock is opened on the main screen.")
                        font.pointSize: screenTools.smallFontPointSize
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        visible: safetyLockCheckbox.checked
                    }
                    
                    Item { Layout.fillHeight: true }
                }
            }
            
            // ====================================================================
            // Tab 2: Servo Configuration
            // ====================================================================
            
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: screenTools.defaultFontPixelWidth
                    spacing: screenTools.defaultFontPixelWidth * 2
                    
                    // ================================================================
                    // Левая панель: список сервоприводов
                    // ================================================================
                    
                    ColumnLayout {
                        Layout.preferredWidth: parent.width * 0.3
                        Layout.fillHeight: true
                        spacing: screenTools.defaultFontPixelHeight / 2
                        
                        QGCLabel {
                            text: qsTr("Servos")
                            font.pointSize: screenTools.mediumFontPointSize
                            font.bold: true
                        }
                        
                        // Список сервоприводов
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            color: qgcPal.windowShade
                            border.color: qgcPal.text
                            border.width: 1
                            radius: 3
                            
                            ListView {
                                id: servoListView
                                anchors.fill: parent
                                anchors.margins: 2
                                clip: true
                                
                                model: ListModel {
                                    id: servoListModel
                                    // TODO: заполнять из osdController/settingsManager
                                }
                                
                                delegate: ItemDelegate {
                                    width: ListView.view.width
                                    height: screenTools.defaultFontPixelHeight * 2.5
                                    highlighted: ListView.isCurrentItem
                                    
                                    contentItem: RowLayout {
                                        spacing: screenTools.defaultFontPixelWidth
                                        
                                        QGCLabel {
                                            text: model.label || qsTr("Servo %1").arg(model.index + 1)
                                            Layout.fillWidth: true
                                        }
                                        
                                        QGCLabel {
                                            text: qsTr("Ch %1").arg(model.channel)
                                            font.pointSize: screenTools.smallFontPointSize
                                            color: qgcPal.textHighlight
                                        }
                                    }
                                    
                                    onClicked: servoListView.currentIndex = index
                                }
                                
                                QGCLabel {
                                    anchors.centerIn: parent
                                    text: qsTr("No servos configured")
                                    visible: servoListModel.count === 0
                                    color: qgcPal.textHighlight
                                }
                            }
                        }
                        
                        QGCButton {
                            text: qsTr("Add Servo")
                            Layout.fillWidth: true
                            enabled: servoListModel.count < 6
                            
                            onClicked: {
                                // TODO: добавить новый серво
                                console.log("Add servo clicked")
                            }
                        }
                    }
                    
                    // ================================================================
                    // Правая панель: редактор выбранного серво
                    // ================================================================
                    
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: screenTools.defaultFontPixelHeight
                        
                        QGCLabel {
                            text: qsTr("Servo Configuration")
                            font.pointSize: screenTools.mediumFontPointSize
                            font.bold: true
                        }
                        
                        // Форма редактирования
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            rowSpacing: screenTools.defaultFontPixelHeight / 2
                            columnSpacing: screenTools.defaultFontPixelWidth
                            enabled: servoListView.currentIndex >= 0
                            
                            QGCLabel { text: qsTr("Label:") }
                            QGCTextField {
                                id: labelField
                                Layout.fillWidth: true
                                placeholderText: qsTr("Servo name")
                            }
                            
                            QGCLabel { text: qsTr("Channel:") }
                            QGCComboBox {
                                id: channelCombo
                                Layout.fillWidth: true
                                model: [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16]
                            }
                            
                            QGCLabel { 
                                text: qsTr("PWM Values:")
                                font.pointSize: screenTools.smallFontPointSize
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                QGCLabel { 
                                    text: qsTr("Ready: 1000") 
                                    font.pointSize: screenTools.smallFontPointSize
                                }
                                QGCLabel { 
                                    text: qsTr("Used: 2000")
                                    font.pointSize: screenTools.smallFontPointSize
                                }
                            }
                            
                            QGCLabel { text: qsTr("Icon Ready:") }
                            RowLayout {
                                Layout.fillWidth: true
                                
                                Rectangle {
                                    width: 32
                                    height: 32
                                    color: qgcPal.windowShade
                                    border.color: qgcPal.text
                                    border.width: 1
                                    
                                    Image {
                                        anchors.fill: parent
                                        anchors.margins: 2
                                        source: "qrc:/Custom/osd/i_ready.png"
                                        fillMode: Image.PreserveAspectFit
                                    }
                                }
                                
                                QGCButton {
                                    text: qsTr("Select...")
                                    Layout.fillWidth: true
                                    onClicked: console.log("Select ready icon")
                                }
                            }
                            
                            QGCLabel { text: qsTr("Icon Used:") }
                            RowLayout {
                                Layout.fillWidth: true
                                
                                Rectangle {
                                    width: 32
                                    height: 32
                                    color: qgcPal.windowShade
                                    border.color: qgcPal.text
                                    border.width: 1
                                    
                                    Image {
                                        anchors.fill: parent
                                        anchors.margins: 2
                                        source: "qrc:/Custom/osd/i_none.png"
                                        fillMode: Image.PreserveAspectFit
                                    }
                                }
                                
                                QGCButton {
                                    text: qsTr("Select...")
                                    Layout.fillWidth: true
                                    onClicked: console.log("Select used icon")
                                }
                            }
                            
                            Item { width: 1; height: 1 }
                            QGCCheckBox {
                                id: showOnMainCheck
                                text: qsTr("Show on main screen")
                                Layout.fillWidth: true
                            }
                        }
                        
                        // Кнопки действий
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: screenTools.defaultFontPixelWidth
                            
                            QGCButton {
                                text: qsTr("Save")
                                Layout.fillWidth: true
                                enabled: servoListView.currentIndex >= 0
                                onClicked: console.log("Save servo")
                            }
                            
                            QGCButton {
                                text: qsTr("Delete")
                                Layout.fillWidth: true
                                enabled: servoListView.currentIndex >= 0
                                onClicked: console.log("Delete servo")
                            }
                        }
                        
                        Item { Layout.fillHeight: true }
                    }
                }
            }
            
            // ====================================================================
            // Tab 3: Icon Manager
            // ====================================================================
            
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: screenTools.defaultFontPixelWidth
                    spacing: screenTools.defaultFontPixelHeight
                    
                    QGCLabel {
                        text: qsTr("Icon Library")
                        font.pointSize: screenTools.mediumFontPointSize
                        font.bold: true
                    }
                    
                    // Grid иконок
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: qgcPal.windowShade
                        border.color: qgcPal.text
                        border.width: 1
                        radius: 3
                        
                        GridView {
                            id: iconGridView
                            anchors.fill: parent
                            anchors.margins: screenTools.defaultFontPixelWidth
                            cellWidth: 100
                            cellHeight: 120
                            clip: true
                            
                            model: ListModel {
                                id: iconLibraryModel
                                // TODO: заполнять из settingsManager
                                ListElement { name: "i_ready.png"; path: "qrc:/Custom/osd/i_ready.png" }
                                ListElement { name: "i_none.png"; path: "qrc:/Custom/osd/i_none.png" }
                            }
                            
                            delegate: Item {
                                width: iconGridView.cellWidth
                                height: iconGridView.cellHeight
                                
                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 5
                                    spacing: 5
                                    
                                    Rectangle {
                                        Layout.alignment: Qt.AlignHCenter
                                        width: 64
                                        height: 64
                                        color: qgcPal.window
                                        border.color: qgcPal.text
                                        border.width: 1
                                        radius: 3
                                        
                                        Image {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            source: model.path
                                            fillMode: Image.PreserveAspectFit
                                            smooth: true
                                        }
                                    }
                                    
                                    QGCLabel {
                                        Layout.fillWidth: true
                                        text: model.name
                                        font.pointSize: screenTools.smallFontPointSize
                                        horizontalAlignment: Text.AlignHCenter
                                        elide: Text.ElideMiddle
                                    }
                                    
                                    QGCButton {
                                        Layout.fillWidth: true
                                        text: "×"
                                        height: screenTools.defaultFontPixelHeight * 1.5
                                        onClicked: console.log("Delete icon:", model.name)
                                    }
                                }
                            }
                            
                            QGCLabel {
                                anchors.centerIn: parent
                                text: qsTr("No icons uploaded")
                                visible: iconLibraryModel.count === 0
                                color: qgcPal.textHighlight
                            }
                        }
                    }
                    
                    QGCButton {
                        text: qsTr("Upload Icon")
                        Layout.fillWidth: true
                        enabled: iconLibraryModel.count < 20
                        onClicked: console.log("Upload icon")
                    }
                    
                    // Default icons
                    QGCLabel {
                        text: qsTr("Default Icons")
                        font.pointSize: screenTools.mediumFontPointSize
                        font.bold: true
                    }
                    
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: screenTools.defaultFontPixelWidth * 2
                        
                        ColumnLayout {
                            Layout.fillWidth: true
                            
                            QGCLabel { text: qsTr("Ready (PWM 1000):") }
                            
                            Rectangle {
                                Layout.preferredWidth: 64
                                Layout.preferredHeight: 64
                                color: qgcPal.window
                                border.color: qgcPal.text
                                border.width: 1
                                
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    source: "qrc:/Custom/osd/i_ready.png"
                                    fillMode: Image.PreserveAspectFit
                                }
                            }
                        }
                        
                        ColumnLayout {
                            Layout.fillWidth: true
                            
                            QGCLabel { text: qsTr("Used (PWM 2000):") }
                            
                            Rectangle {
                                Layout.preferredWidth: 64
                                Layout.preferredHeight: 64
                                color: qgcPal.window
                                border.color: qgcPal.text
                                border.width: 1
                                
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    source: "qrc:/Custom/osd/i_none.png"
                                    fillMode: Image.PreserveAspectFit
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
