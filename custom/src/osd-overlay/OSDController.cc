#include "OSDController.h"
#include "OSDSettingsManager.h"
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
    return _settingsManager->getSafetyLockEnabled();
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
    if (_settingsManager->getSafetyLockEnabled() && !_safetyLockActive) {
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

void OSDController::setSafetyLockEnabled(bool enabled)
{
    qCDebug(OSDControllerLog) << "Setting safety lock enabled to:" << enabled;
    _settingsManager->setSafetyLockEnabled(enabled);
    // Signal будет автоматически отправлен из settingsManager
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
        
        _cachedVisibleServos.append(servoData);
    }
    
    qCDebug(OSDControllerLog) << "Updated visible servos:" << _cachedVisibleServos.count();
    emit visibleServosChanged();
}
