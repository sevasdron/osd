/****************************************************************************
 *
 * OSD Settings
 * Настройки плагина OSD для QGroundControl
 *
 ****************************************************************************/

#pragma once

#include <QtQmlIntegration/QtQmlIntegration>

#include "SettingsGroup.h"

/// OSD Plugin Settings
class OSDSettings : public SettingsGroup
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("")
    
public:
    OSDSettings(QObject* parent = nullptr);

    DEFINE_SETTING_NAME_GROUP()

    // Safety Lock setting
    DEFINE_SETTINGFACT(safetyLockEnabled)
    
    // TODO: В будущем добавить другие настройки через DEFINE_SETTINGFACT:
    // - defaultIconReady
    // - defaultIconUsed
    // - максимально количество сервов и т.д.
};
