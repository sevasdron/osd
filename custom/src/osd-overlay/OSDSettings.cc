/****************************************************************************
 *
 * OSD Settings Implementation
 *
 ****************************************************************************/

#include "OSDSettings.h"

#include <QtCore/QSettings>

// Define the settings group
DECLARE_SETTINGGROUP(OSD, "OSD")
{
    // Инициализация при создании группы
    qDebug() << "OSD Settings Group initialized";
}

// Define individual settings
DECLARE_SETTINGSFACT(OSDSettings, safetyLockEnabled)

// TODO: добавить другие настройки:
// DECLARE_SETTINGSFACT(OSDSettings, defaultIconReady)
// DECLARE_SETTINGSFACT(OSDSettings, defaultIconUsed)
