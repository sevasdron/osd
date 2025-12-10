#include "OSDController.h"
#include "OSDSettingsManager.h"
#include "../CustomPlugin.h"
#include "OSDSettings.h"
#include "QGCApplication.h"
#include "MultiVehicleManager.h"
#include "Vehicle.h"

#include <QtCore/QDebug>
#include <QtCore/QVariantMap>

Q_LOGGING_CATEGORY(OSDControllerLog, "OSD.Controller")

// Singleton instance
Q_GLOBAL_STATIC(OSDController, _osdControllerInstance)

OSDController* OSDController::instance()
{
    return _osdControllerInstance;
}

// QML singleton create function
OSDController* OSDController::create(QQmlEngine* qmlEngine, QJSEngine* jsEngine)
{
    Q_UNUSED(qmlEngine)
    Q_UNUSED(jsEngine)
    
    // Return the singleton instance
    // QML engine will take ownership, but we keep static instance alive
    OSDController* inst = instance();
    QQmlEngine::setObjectOwnership(inst, QQmlEngine::CppOwnership);
    return inst;
}

OSDController::OSDController(QObject* parent)
    : QObject(parent)
    , _settingsManager(new OSDSettingsManager(this))
{
    qCDebug(OSDControllerLog) << "Initializing OSD Controller";
    
    _hookActiveVehicleSignals();
    _hookSettingsManagerSignals();
    _updateVisibleServos();

    // Hook up safetyLockEnabled from Fact
    auto* customPlugin = qobject_cast<CustomPlugin*>(CustomPlugin::instance());
    if (customPlugin && customPlugin->osdSettings()) {
        Fact* safetyLockFact = customPlugin->osdSettings()->safetyLockEnabled();
        connect(safetyLockFact, &Fact::rawValueChanged, this, &OSDController::safetyLockEnabledChanged);
    }
}

OSDController::~OSDController()
{
    qCDebug(OSDControllerLog) << "Destroying OSD Controller";
}

// ============================================================================
// Q_PROPERTY getters
// ============================================================================

bool OSDController::connected() const
{
    return _activeVehicle() != nullptr;
}

QVariantList OSDController::visibleServos()
{
    return _cachedVisibleServos;
}

bool OSDController::safetyLockEnabled() const
{
    auto* customPlugin = qobject_cast<CustomPlugin*>(CustomPlugin::instance());
    if (customPlugin && customPlugin->osdSettings()) {
        return customPlugin->osdSettings()->safetyLockEnabled()->rawValue().toBool();
    }
    return false;
}


bool OSDController::canAddServo() const
{
    return _settingsManager->servoCount() < 6;
}

QStringList OSDController::availableIcons() const
{
    QStringList icons = {
        "qrc:/Custom/osd/i_ready.png",
        "qrc:/Custom/osd/i_none.png",
        "qrc:/Custom/osd/lock_open.png", 
        "qrc:/Custom/osd/lock_closed.png"
    };

    icons.append(customIcons());

    return icons;
}

QStringList OSDController::customIcons() const
{
    QStringList icons;
    // Добавляем пользовательские иконки
    if (_settingsManager) {
        for (const auto& icon : _settingsManager->getIcons()) {
            if (icon.path.startsWith("/")) {
                 icons.append("file://" + icon.path);
            } else {
                 icons.append(icon.path);
            }
        }
    }
    return icons;
}

void OSDController::addCustomIcon(const QString& path)
{
    if (_settingsManager) {
        // Удаляем префикс file:// если есть (для Linux/Windows путей из QML)
        QString localPath = path;
        if (localPath.startsWith("file://")) {
            localPath = localPath.mid(7);
        }
#ifdef Q_OS_WIN
        if (localPath.startsWith("/")) {
             localPath = localPath.mid(1); // /C:/path -> C:/path
        }
#endif
        _settingsManager->addIcon(localPath);
    }
}

void OSDController::deleteCustomIcon(const QString& path)
{
    if (_settingsManager) {
        // Извлекаем имя файла из пути или передаем путь целиком, 
        // но OSDSettingsManager::deleteIcon принимает имя файла.
        // Поэтому нужно найти иконку по полному пути или извлечь имя.
        // Однако OSDSettingsManager::deleteIcon удаляет по имени.
        // Это может быть проблемой если имена совпадают, но пока допустим так.
        
        // Сначала очистим путь от file://
        QString localPath = path;
        if (localPath.startsWith("file://")) {
            localPath = localPath.mid(7);
        }
        
        QFileInfo fi(localPath);
        _settingsManager->deleteIcon(fi.fileName());
    }
}

// ============================================================================
// Q_PROPERTY setters
// ============================================================================

void OSDController::setSafetyLockActive(bool active)
{
    if (_safetyLockActive != active) {
        _safetyLockActive = active;
        qCDebug(OSDControllerLog) << "Safety lock" << (active ? "UNLOCKED" : "LOCKED");
        emit safetyLockActiveChanged();
        _updateVisibleServos();
    }
}

void OSDController::setSafetyLockEnabled(bool enabled)
{
    if (safetyLockEnabled() != enabled) {
        auto* customPlugin = qobject_cast<CustomPlugin*>(CustomPlugin::instance());
        if (customPlugin && customPlugin->osdSettings()) {
            customPlugin->osdSettings()->safetyLockEnabled()->setRawValue(enabled);
        }
        // OSDSettingsManager::onSafetyLockEnabledChanged will trigger, we just emit here if needed
        // but actually we rely on settings manager signal hook
    }
}

// ============================================================================
// Q_INVOKABLE methods
// ============================================================================

void OSDController::toggleServo(int index)
{
    Vehicle* v = _activeVehicle();
    if (!v) {
        qCWarning(OSDControllerLog) << "Cannot toggle servo - no active vehicle";
        return;
    }
    
    // Safety lock проверка
    if (safetyLockEnabled() && !_safetyLockActive) {
        qCWarning(OSDControllerLog) << "Cannot toggle servo - safety lock is active";
        return;
    }
    
    // Получаем конфиг серво
    ServoConfig config = _settingsManager->getServoConfig(index);
    if (config.channel < 1 || config.channel > 16) {
        qCWarning(OSDControllerLog) << "Invalid servo config at index:" << index;
        return;
    }
    
    // Toggle: если currentState = false (ready), переключаем в true (used) и наоборот
    // false (ready) -> PWM 1000
    // true (used)   -> PWM 2000
    int targetPwm = config.currentState ? 1000 : 2000;
    
    qCDebug(OSDControllerLog) << "Toggling servo" << index 
                              << "channel" << config.channel
                              << "from" << (config.currentState ? "USED" : "READY")
                              << "to" << (config.currentState ? "READY" : "USED")
                              << "PWM:" << targetPwm;
    
    // Отправка MAVLink команды
    _sendServoCommand(config.channel, targetPwm);
    
    // Обновление состояния в настройках
    config.currentState = !config.currentState;
    _settingsManager->setServoConfig(index, config);
    
    // Обновление кэша для QML
    _updateVisibleServos();
}

bool OSDController::getServoState(int index)
{
    ServoConfig config = _settingsManager->getServoConfig(index);
    return config.currentState;
}

void OSDController::toggleSafetyLock()
{
    _safetyLockActive = !_safetyLockActive;
    emit safetyLockActiveChanged();
    qCDebug(OSDControllerLog) << "Safety lock toggled to:" << (_safetyLockActive ? "ACTIVE/READY" : "SAFE/LOCKED");
}

void OSDController::addServo()
{
    if (canAddServo()) {
        ServoConfig config;
        config.index = _settingsManager->servoCount(); // Next index
        config.label = QString("Servo %1").arg(config.index + 1);
        config.channel = 5 + config.index; // Default channels 5, 6, etc.
        config.showOnMain = true;
        
        _settingsManager->setServoConfig(config.index, config);
        
        _updateVisibleServos();
        emit canAddServoChanged();
        qCDebug(OSDControllerLog) << "Added servo" << config.index;
    }
}

void OSDController::deleteServo(int index)
{
    _settingsManager->deleteServo(index);
    _updateVisibleServos();
    emit canAddServoChanged();
    qCDebug(OSDControllerLog) << "Deleted servo" << index;
}

void OSDController::updateServoLabel(int index, const QString& label)
{
    ServoConfig config = _settingsManager->getServoConfig(index);
    config.label = label;
    _settingsManager->setServoConfig(index, config);
    _updateVisibleServos();
    qCDebug(OSDControllerLog) << "Servo" << index << "label updated to:" << label;
}

void OSDController::updateServoChannel(int index, int channel)
{
    ServoConfig config = _settingsManager->getServoConfig(index);
    config.channel = channel;
    _settingsManager->setServoConfig(index, config);
    _updateVisibleServos();
    qCDebug(OSDControllerLog) << "Servo" << index << "channel updated to:" << channel;
}

void OSDController::updateServoPwmMin(int index, int pwm)
{
    ServoConfig config = _settingsManager->getServoConfig(index);
    config.pwmMin = pwm;
    _settingsManager->setServoConfig(index, config);
    qCDebug(OSDControllerLog) << "Servo" << index << "PWM Min updated to:" << pwm;
}

void OSDController::updateServoPwmMax(int index, int pwm)
{
    ServoConfig config = _settingsManager->getServoConfig(index);
    config.pwmMax = pwm;
    _settingsManager->setServoConfig(index, config);
    qCDebug(OSDControllerLog) << "Servo" << index << "PWM Max updated to:" << pwm;
}

void OSDController::updateServoShowOnMain(int index, bool show)
{
    ServoConfig config = _settingsManager->getServoConfig(index);
    config.showOnMain = show;
    _settingsManager->setServoConfig(index, config);
    _updateVisibleServos();
    qCDebug(OSDControllerLog) << "Servo" << index << "showOnMain updated to:" << show;
}

void OSDController::updateServoIconReady(int index, const QString& iconPath)
{
    ServoConfig config = _settingsManager->getServoConfig(index);
    config.iconReady = iconPath;
    _settingsManager->setServoConfig(index, config);
    _updateVisibleServos();
    qCDebug(OSDControllerLog) << "Servo" << index << "iconReady updated to:" << iconPath;
}

void OSDController::updateServoIconUsed(int index, const QString& iconPath)
{
    ServoConfig config = _settingsManager->getServoConfig(index);
    config.iconUsed = iconPath;
    _settingsManager->setServoConfig(index, config);
    _updateVisibleServos();
    qCDebug(OSDControllerLog) << "Servo" << index << "iconUsed updated to:" << iconPath;
}



// ============================================================================
// Приватные методы
// ============================================================================

void OSDController::_hookActiveVehicleSignals()
{
    auto* mgr = MultiVehicleManager::instance();
    if (!mgr) {
        qCWarning(OSDControllerLog) << "MultiVehicleManager not available";
        return;
    }

    // Следим за сменой активного vehicle
    connect(mgr, &MultiVehicleManager::activeVehicleChanged,
            this, &OSDController::connectedChanged);
    
    // Триггер сразу
    emit connectedChanged();
}

void OSDController::_hookSettingsManagerSignals()
{
    // При изменении конфигов сервов - обновляем список
    connect(_settingsManager, &OSDSettingsManager::servoConfigsChanged,
            this, &OSDController::_updateVisibleServos);
    
    // При изменении safety lock настройки - передаём signal в QML
    connect(_settingsManager, &OSDSettingsManager::safetyLockEnabledChanged,
            this, &OSDController::safetyLockEnabledChanged);

    // При изменении списка иконок
    connect(_settingsManager, &OSDSettingsManager::iconsChanged,
            this, &OSDController::availableIconsChanged);
}

Vehicle* OSDController::_activeVehicle() const
{
    auto* mgr = MultiVehicleManager::instance();
    if (!mgr) {
        return nullptr;
    }
    return mgr->activeVehicle();
}

void OSDController::_sendServoCommand(int channel, int pwm)
{
    Vehicle* v = _activeVehicle();
    if (!v) {
        qCWarning(OSDControllerLog) << "Cannot send servo command - no active vehicle";
        return;
    }
    
    // Отправка MAVLink команды MAV_CMD_DO_SET_SERVO
    // param1 = servo number (channel)
    // param2 = PWM value (1000-2000)
    // остальные параметры = 0
    
    qCDebug(OSDControllerLog) << "Sending MAV_CMD_DO_SET_SERVO:" 
                              << "channel=" << channel 
                              << "pwm=" << pwm;
    
    v->sendMavCommand(
        v->defaultComponentId(),        // target_component
        MAV_CMD_DO_SET_SERVO,           // command (183)
        true,                           // showError
        static_cast<float>(channel),    // param1: servo number
        static_cast<float>(pwm),        // param2: PWM value
        0.0f,                           // param3: unused
        0.0f,                           // param4: unused
        0.0f,                           // param5: unused
        0.0f,                           // param6: unused
        0.0f                            // param7: unused
    );
}

void OSDController::_updateVisibleServos()
{
    _cachedVisibleServos.clear();
    
    QList<ServoConfig> allServos = _settingsManager->getServoConfigs();
    
    for (const ServoConfig& config : allServos) {
        // Показываем только те, у которых showOnMain = true
        if (!config.showOnMain) {
            continue;
        }
        
        // Создаём QVariantMap для QML
        QVariantMap servoData;
        servoData["index"] = config.index;
        servoData["channel"] = config.channel;
        servoData["label"] = config.label;
        servoData["iconReady"] = config.iconReady;
        servoData["iconUsed"] = config.iconUsed;
        servoData["currentState"] = config.currentState;
        servoData["pwmMin"] = config.pwmMin;
        servoData["pwmMax"] = config.pwmMax;
        servoData["showOnMain"] = config.showOnMain;
        
        _cachedVisibleServos.append(servoData);
    }
    
    qCDebug(OSDControllerLog) << "Updated visible servos:" << _cachedVisibleServos.count();
    emit visibleServosChanged();
}
