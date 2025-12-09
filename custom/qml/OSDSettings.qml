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

import Custom.OSD 1.0

Item {
    anchors.fill: parent
    
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    
    // OSD контроллер (QML singleton instance)
    property var osdController: null
    property var _settingsManager: null
    
    Component.onCompleted: {
        osdController = OSDController
        _settingsManager = osdController._settingsManager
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
    
    //==================================================================================
    // Safety Lock Settings
    //=================================================================================
    
    SettingsGroupLayout {
        Layout.fillWidth: true
        heading: qsTr("Safety Lock")
        
        QGCLabel {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: qsTr("Safety lock prevents accidental servo activation on the main screen.")
        }
        
        FactCheckBoxSlider {
            Layout.fillWidth: true
            text: qsTr("Enable Safety Lock")
            fact: QGroundControl.corePlugin.osdSettings.safetyLockEnabled
        }
    }
    
    // ============================================================================
    // Servo Configuration
    
    SettingsGroupLayout {
        Layout.fillWidth: true
        heading: qsTr("Servo Configuration")
        headingDescription: qsTr("Configure up to 6 servo controls for the main screen.")
        
        QGCLabel {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: qsTr("Servos: 1 configured, 5 available")
        }
        
        // Список сервов - простая версия
        Repeater {
            model: 1 // TODO: load from osdController
            
            delegate: Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 3
                color: qgcPal.windowShade
                radius: ScreenTools.defaultFontPixelWidth * 0.5
                
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScreenTools.defaultFontPixelWidth
                    spacing: ScreenTools.defaultFontPixelWidth
                    
                    QGCLabel {
                        text: "Test Servo"
                        Layout.fillWidth: true
                    }
                    
                    QGCLabel {
                        text: "Ch 5"
                        color: qgcPal.textHighlight
                    }
                    
                    QGCButton {
                        text: qsTr("Edit")
                        onClicked: console.log("Edit servo")
                    }
                }
            }
        }
        
        QGCButton {
            Layout.fillWidth: true
            text: qsTr("Add Servo")
            enabled: true // TODO: check count < 6
            onClicked: console.log("Add servo")
        }
    }
    
    // ============================================================================
    // Icon Library
    // ============================================================================
    
    SettingsGroupLayout {
        Layout.fillWidth: true
        heading: qsTr("Icon Library")
        headingDescription: qsTr("Upload custom icons for servo states. Maximum 20 icons.")
        
        QGCLabel {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: qsTr("Icons: 2 default, 18 slots available")
        }
        
        GridLayout {
            Layout.fillWidth: true
            columns: 4
            rowSpacing: ScreenTools.defaultFontPixelWidth
            columnSpacing: ScreenTools.defaultFontPixelWidth
            
            // Default icons preview
            Repeater {
                model: 2
                
                delegate: Rectangle {
                    Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 8
                    Layout.preferredHeight: ScreenTools.defaultFontPixelWidth * 8
                    color: qgcPal.window
                    border.color: qgcPal.text
                    border.width: 1
                    radius: ScreenTools.defaultFontPixelWidth * 0.5
                    
                    Image {
                        anchors.fill: parent
                        anchors.margins: ScreenTools.defaultFontPixelWidth * 0.5
                        source: index === 0 ? "qrc:/Custom/osd/i_ready.png" : "qrc:/Custom/osd/i_none.png"
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                }
            }
        }
        
        QGCButton {
            Layout.fillWidth: true
            text: qsTr("Upload Icon")
            enabled: true // TODO: check count < 20
            onClicked: console.log("Upload icon")
        }
    }
    
    // ============================================================================
    // Default Icons
    // ============================================================================
    
    SettingsGroupLayout {
        Layout.fillWidth: true
        heading: qsTr("Default Icons")
        
        RowLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelWidth * 2
            
            // Ready icon
            ColumnLayout {
                QGCLabel {
                    text: qsTr("Ready (PWM 1000):")
                }
                
                Rectangle {
                    Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 10
                    Layout.preferredHeight: ScreenTools.defaultFontPixelWidth * 10
                    color: qgcPal.window
                    border.color: qgcPal.text
                    border.width: 1
                    
                    Image {
                        anchors.fill: parent
                        anchors.margins: ScreenTools.defaultFontPixelWidth * 0.5
                        source: "qrc:/Custom/osd/i_ready.png"
                        fillMode: Image.PreserveAspectFit
                    }
                }
                
                QGCButton {
                    Layout.fillWidth: true
                    text: qsTr("Select...")
                    onClicked: console.log("Select ready icon")
                }
            }
            
            // Used icon
            ColumnLayout {
                QGCLabel {
                    text: qsTr("Used (PWM 2000):")
                }
                
                Rectangle {
                    Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 10
                    Layout.preferredHeight: ScreenTools.defaultFontPixelWidth * 10
                    color: qgcPal.window
                    border.color: qgcPal.text
                    border.width: 1
                    
                    Image {
                        anchors.fill: parent
                        anchors.margins: ScreenTools.defaultFontPixelWidth * 0.5
                        source: "qrc:/Custom/osd/i_none.png"
                        fillMode: Image.PreserveAspectFit
                    }
                }
                
                QGCButton {
                    Layout.fillWidth: true
                    text: qsTr("Select...")
                    onClicked: console.log("Select used icon")
                }
            }
        }
    }
    } // ColumnLayout
    } // QGCFlickable
} // Item
