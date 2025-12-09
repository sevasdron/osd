#pragma once

#include <QtCore/QObject>
#include <QtCore/QVariantList>
#include <QtCore/QLoggingCategory>

Q_DECLARE_LOGGING_CATEGORY(OSDControllerLog)

class Vehicle;
class OSDSettingsManager;

/// Контроллер OSD плагина для QML
///
/// Предоставляет интерфейс для:
/// - Toggle управления сервоприводами через MAVLink
/// - Получения списка видимых сервов для отображения
/// - Safety lock функциональности
class OSDController : public QObject
{
    Q_OBJECT
    
    // Подключен ли vehicle
    Q_PROPERTY(bool connected READ connected NOTIFY connectedChanged)
    
    // Список видимых сервоприводов для отображения на главном экране
    // Каждый элемент - QVariantMap с полями:
    //   - index: int
    //   - channel: int
    //   - label: QString
    //   - iconReady: QString
    //   - iconUsed: QString
    //   - currentState: bool
    Q_PROPERTY(QVariantList visibleServos READ visibleServos NOTIFY visibleServosChanged)
    
    // Safety lock активен (кнопки разблокированы)
    Q_PROPERTY(bool safetyLockActive READ safetyLockActive WRITE setSafetyLockActive NOTIFY safetyLockActiveChanged)
    
    // Safety lock включён в настройках
    Q_PROPERTY(bool safetyLockEnabled READ safetyLockEnabled NOTIFY safetyLockEnabledChanged)

public:
    explicit OSDController(QObject* parent = nullptr);
    ~OSDController() override;
    
    // QML singleton create function
    static OSDController* create(QQmlEngine* qmlEngine, QJSEngine* jsEngine);
    
    // Singleton instance
    static OSDController* instance();

    // Getters для Q_PROPERTY
    bool connected() const;
    QVariantList visibleServos();
    bool safetyLockActive() const { return _safetyLockActive; }
    bool safetyLockEnabled() const;
    
    // Setters
    void setSafetyLockActive(bool active);

    // QML Invokable методы
    
    /// Toggle серво (переключает между PWM 1000 и 2000)
    /// @param index Индекс серво в списке (0-5)
    Q_INVOKABLE void toggleServo(int index);
    
    /// Получить текущее состояние серво
    /// @param index Индекс серво (0-5)
    /// @return true если "used" (PWM 2000), false если "ready" (PWM 1000)
    Q_INVOKABLE bool getServoState(int index);
    Q_INVOKABLE void setSafetyLockEnabled(bool enabled);

signals:
    void connectedChanged();
    void visibleServosChanged();
    void safetyLockActiveChanged();
    void safetyLockEnabledChanged();

private:
    void _hookActiveVehicleSignals();
    void _hookSettingsManagerSignals();
    Vehicle* _activeVehicle() const;
    void _sendServoCommand(int channel, int pwm);
    void _updateVisibleServos();

    OSDSettingsManager* _settingsManager = nullptr;
    QVariantList _cachedVisibleServos;
    bool _safetyLockActive = false;
};
