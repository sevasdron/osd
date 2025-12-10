/**
 * OSDSettings.qml
 * 
 * Страница настроек OSD плагина в Application Settings
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FactControls
import QGroundControl.Controls
import QGroundControl.FactControls

import Custom.OSD 1.0

Item {
    anchors.fill: parent
    
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    
    // OSD контроллер доступен как context property "osdController"

    
    Component.onCompleted: {
        // osdController автоматически доступен
    }
    
    QGCFlickable {
        anchors.fill: parent
        contentHeight: settingsColumn.height
        contentWidth: parent.width
        clip: true
        
        ColumnLayout {
            id: settingsColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: ScreenTools.defaultFontPixelWidth
            spacing: ScreenTools.defaultFontPixelHeight
            
            // ============================================================================
            // General Settings (Safety Lock)
            
            SettingsGroupLayout {
                Layout.fillWidth: true
                heading: qsTr("General Settings")
                
                // Safety Lock Toggle
                FactCheckBoxSlider {
                    Layout.fillWidth: true
                    text: qsTr("Safety Lock Enabled")
                    fact: QGroundControl.corePlugin.osdSettings.safetyLockEnabled
                    visible: true
                }
                
                QGCLabel {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: qsTr("When enabled, adds a lock button to the Fly View. Servos cannot be controlled until unlocked.")
                    font.pointSize: ScreenTools.smallFontPointSize
                    color: qgcPal.text
                    opacity: 0.6
                }
            }
            
            // ============================================================================
            // Servo Configuration
            
            SettingsGroupLayout {
                Layout.fillWidth: true
                heading: qsTr("Servo Configuration")
                headingDescription: qsTr("Configure up to 6 servo controls for the main screen.")
                
                Repeater {
                    model: osdController ? osdController.visibleServos : []
                    
                    delegate: ColumnLayout {
                        Layout.fillWidth: true
                        spacing: ScreenTools.defaultFontPixelHeight / 2
                        
                        // Разделитель (Disabled as SettingsGroupLayout handles it)
                        /*
                        Rectangle {
                            Layout.fillWidth: true
                            height: 1
                            color: qgcPal.groupBorder
                            visible: index > 0
                        }
                        */
                        
                        RowLayout {
                            Layout.fillWidth: true
                            
                            QGCLabel {
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                text: qsTr("Servo #%1").arg(modelData.index + 1)
                                font.bold: true
                            }
                            
                            QGCButton {
                                text: qsTr("Delete")
                                onClicked: if (osdController) osdController.deleteServo(modelData.index)
                            }
                        }
                        
                        // Label
                        RowLayout {
                            Layout.fillWidth: true
                            
                            QGCLabel {
                                text: qsTr("Label:")
                                Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 10
                            }
                            
                            QGCTextField {
                                Layout.fillWidth: true
                                color: qgcPal.buttonText
                                background: Rectangle {
                                    border.width:   parent.validationError ? 2 : (qgcPal.globalTheme === QGCPalette.Light ? 1 : 0)
                                    border.color:   parent.validationError ? qgcPal.colorRed : qgcPal.buttonBorder
                                    radius:         ScreenTools.defaultBorderRadius
                                    color:          qgcPal.button
                                    implicitWidth:  ScreenTools.implicitTextFieldWidth
                                    implicitHeight: ScreenTools.implicitTextFieldHeight
                                }
                                text: modelData.label
                                placeholderText: qsTr("Enter servo name...")
                                onEditingFinished: if (osdController) osdController.updateServoLabel(modelData.index, text)
                                onActiveFocusChanged: if (!activeFocus && osdController) osdController.updateServoLabel(modelData.index, text)
                            }
                        }
                        
                        // Channel
                        RowLayout {
                            Layout.fillWidth: true
                             
                            QGCLabel {
                                text: qsTr("Channel:")
                                Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 10
                            }
                            
                            QGCComboBox {
                                Layout.fillWidth: true
                                model: [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16]
                                currentIndex: modelData.channel - 1
                                onActivated: (index) => {
                                    if (osdController) osdController.updateServoChannel(modelData.index, index + 1)
                                }
                            }
                        }
                        
                        // PWM Range
                        RowLayout {
                            Layout.fillWidth: true
                            
                            QGCLabel {
                                text: qsTr("PWM (Ready):")
                                Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 10
                            }
                            
                            QGCTextField {
                                Layout.fillWidth: true
                                color: qgcPal.buttonText
                                background: Rectangle {
                                    border.width:   parent.validationError ? 2 : (qgcPal.globalTheme === QGCPalette.Light ? 1 : 0)
                                    border.color:   parent.validationError ? qgcPal.colorRed : qgcPal.buttonBorder
                                    radius:         ScreenTools.defaultBorderRadius
                                    color:          qgcPal.button
                                    implicitWidth:  ScreenTools.implicitTextFieldWidth
                                    implicitHeight: ScreenTools.implicitTextFieldHeight
                                }
                                text: modelData.pwmMin
                                placeholderText: "900-2000"
                                inputMethodHints: Qt.ImhDigitsOnly
                                validator: IntValidator { bottom: 900; top: 2000 }
                                onEditingFinished: if (osdController) osdController.updateServoPwmMin(modelData.index, parseInt(text))
                                onActiveFocusChanged: if (!activeFocus && acceptableInput && osdController) osdController.updateServoPwmMin(modelData.index, parseInt(text))
                            }
                            
                            QGCLabel { text: qsTr(" (Used):") }
                            
                            QGCTextField {
                                Layout.fillWidth: true
                                color: qgcPal.buttonText
                                background: Rectangle {
                                    border.width:   parent.validationError ? 2 : (qgcPal.globalTheme === QGCPalette.Light ? 1 : 0)
                                    border.color:   parent.validationError ? qgcPal.colorRed : qgcPal.buttonBorder
                                    radius:         ScreenTools.defaultBorderRadius
                                    color:          qgcPal.button
                                    implicitWidth:  ScreenTools.implicitTextFieldWidth
                                    implicitHeight: ScreenTools.implicitTextFieldHeight
                                }
                                text: modelData.pwmMax
                                placeholderText: "900-2000"
                                inputMethodHints: Qt.ImhDigitsOnly
                                validator: IntValidator { bottom: 900; top: 2000 }
                                onEditingFinished: if (osdController) osdController.updateServoPwmMax(modelData.index, parseInt(text))
                                onActiveFocusChanged: if (!activeFocus && acceptableInput && osdController) osdController.updateServoPwmMax(modelData.index, parseInt(text))
                            }
                        }
                        
                        // Icon Selection
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: ScreenTools.defaultFontPixelWidth
                            
                            // Ready Icon
                            ColumnLayout {
                                Layout.fillWidth: true
                                QGCLabel { text: qsTr("Icon (Ready/Off)") }
                                QGCComboBox {
                                    Layout.fillWidth: true
                                    model: osdController ? osdController.availableIcons : []
                                    // Находим индекс текущей иконки в модели
                                    currentIndex: model.indexOf(modelData.iconReady)
                                    onActivated: (index) => {
                                        if (osdController) {
                                            var iconPath = osdController.availableIcons[index]
                                            osdController.updateServoIconReady(modelData.index, iconPath)
                                        }
                                    }
                                }
                                // Preview
                                Image {
                                    Layout.alignment: Qt.AlignHCenter
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    source: modelData.iconReady
                                    fillMode: Image.PreserveAspectFit
                                }
                            }
                            
                            // Used Icon
                            ColumnLayout {
                                Layout.fillWidth: true
                                QGCLabel { text: qsTr("Icon (Used/On)") }
                                QGCComboBox {
                                    Layout.fillWidth: true
                                    model: osdController ? osdController.availableIcons : []
                                    currentIndex: model.indexOf(modelData.iconUsed)
                                    onActivated: (index) => {
                                        if (osdController) {
                                            var iconPath = osdController.availableIcons[index]
                                            osdController.updateServoIconUsed(modelData.index, iconPath)
                                        }
                                    }
                                }
                                // Preview
                                Image {
                                    Layout.alignment: Qt.AlignHCenter
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    source: modelData.iconUsed
                                    fillMode: Image.PreserveAspectFit
                                }
                            }
                        }
                        
                        // Show on Main
                        FactCheckBoxSlider {
                            Layout.fillWidth: true
                            text: qsTr("Show on Main View")
                            checked: modelData.showOnMain
                            onClicked: if (osdController) osdController.updateServoShowOnMain(modelData.index, checked)
                        }
                    }
                }
                
                // Add Button
                QGCButton {
                    Layout.fillWidth: true
                    text: qsTr("Add New Servo")
                    enabled: osdController ? osdController.canAddServo : false
                    onClicked: if (osdController) osdController.addServo()
                }
            }
            
            // ============================================================================
            // Icon Library
            
            SettingsGroupLayout {
                Layout.fillWidth: true
                heading: qsTr("Icon Library")
                headingDescription: qsTr("Upload custom icons for servo states. Max 20 icons.")
                
                QGCLabel {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: qsTr("Standard icons are always available. Upload your own PNG files (64x64 recommended).")
                    font.pointSize: ScreenTools.smallFontPointSize
                    color: qgcPal.text
                    opacity: 0.6
                }
                
                Flow {
                    Layout.fillWidth: true
                    spacing: ScreenTools.defaultFontPixelWidth
                    
                    Repeater {
                        model: osdController ? osdController.customIcons : []
                        delegate: Rectangle {
                            width: ScreenTools.defaultFontPixelWidth * 10
                            height: ScreenTools.defaultFontPixelWidth * 10
                            color: qgcPal.windowShade
                            border.color: qgcPal.groupBorder
                            border.width: 1
                            radius: 4
                            
                            // Картинка
                            Image {
                                anchors.fill: parent
                                anchors.margins: 4
                                source: modelData
                                fillMode: Image.PreserveAspectFit
                            }
                            
                            // Кнопка удаления (только для пользовательских иконок)
                            // Определяем стандартные по префиксу qrc:/Custom/osd/
                            QGCButton {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 2
                                width: ScreenTools.defaultFontPixelWidth * 3
                                height: ScreenTools.defaultFontPixelWidth * 3
                                text: "X"
                                visible: !modelData.toString().startsWith("qrc:/Custom/osd/")
                                onClicked: if (osdController) osdController.deleteCustomIcon(modelData)
                            }
                        }
                    }
                }
                
                QGCButton {
                    text: qsTr("Select Icon File...")
                    onClicked: fileDialog.openForLoad()
                
                    QGCFileDialog {
                        id: fileDialog
                        title: qsTr("Select Icon")
                        nameFilters: [qsTr("Image Files (*.png *.jpg *.svg)"), qsTr("All Files (*)")]
                        onAcceptedForLoad: (file) => {
                            if (osdController) {
                                osdController.addCustomIcon(file)
                            }
                        }
                    }
                }
            }
        }
    }
}
