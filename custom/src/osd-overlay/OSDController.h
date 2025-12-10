#pragma once

#include <QtCore/QObject>
#include <QtCore/QVariantList>
#include <QtCore/QLoggingCategory>
#include <QtQml/QQmlEngine>

Q_DECLARE_LOGGING_CATEGORY(OSDControllerLog)

class Vehicle;
class OSDSettingsManager;
class QJSEngine;

/// Контроллер OSD плагина для QML
///
/// Предоставляет интерфейс для:
/// - Toggle управления сервоприводами через MAVLink
/// - Получения списка видимых сервов для отображения
/// - Safety lock функциональности
class OSDController : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    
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

    // Можно ли добавить ещё сервопривод (лимит 6)
    // Можно ли добавить ещё сервопривод (лимит 6)
    Q_PROPERTY(bool canAddServo READ canAddServo NOTIFY canAddServoChanged)

    // Список доступных имен иконок для выбора в UI (все)
    Q_PROPERTY(QStringList availableIcons READ availableIcons NOTIFY availableIconsChanged)

    // Список только пользовательских иконок (для библиотеки)
    Q_PROPERTY(QStringList customIcons READ customIcons NOTIFY availableIconsChanged)

public:
    // QML Singleton factory
    static OSDController* create(QQmlEngine* qmlEngine, QJSEngine* jsEngine);
    
    explicit OSDController(QObject* parent = nullptr);
    ~OSDController() override;
    
    // Singleton instance
    static OSDController* instance();

    // Getters для Q_PROPERTY
    bool connected() const;
    QVariantList visibleServos();
    bool safetyLockActive() const { return _safetyLockActive; }
    bool safetyLockEnabled() const;
    bool canAddServo() const;
    
    // Setters
    void setSafetyLockActive(bool active);
    void setSafetyLockEnabled(bool enabled);

    // Q_INVOKABLE methods
    Q_INVOKABLE void toggleServo(int index);
    Q_INVOKABLE bool getServoState(int index);
    Q_INVOKABLE void toggleSafetyLock();  // Переключает safety lock
    
    // Методы управления списком сервоприводов
    Q_INVOKABLE void addServo();
    Q_INVOKABLE void deleteServo(int index);

    // Методы обновления параметров (вызываются из QML)
    Q_INVOKABLE void updateServoLabel(int index, const QString& label);
    Q_INVOKABLE void updateServoChannel(int index, int channel);
    Q_INVOKABLE void updateServoPwmMin(int index, int pwm);
    Q_INVOKABLE void updateServoPwmMax(int index, int pwm);


    Q_INVOKABLE void updateServoShowOnMain(int index, bool show);
    Q_INVOKABLE void updateServoIconReady(int index, const QString& iconPath);
    Q_INVOKABLE void updateServoIconUsed(int index, const QString& iconPath);

    /// Добавить пользовательскую иконку
    Q_INVOKABLE void addCustomIcon(const QString& path);
    
    /// Удалить пользовательскую иконку
    Q_INVOKABLE void deleteCustomIcon(const QString& path);
    
    // Получить список доступных икон
    QStringList availableIcons() const;
    QStringList customIcons() const;


signals:
    void connectedChanged();
    void visibleServosChanged();
    void safetyLockActiveChanged();
    void safetyLockEnabledChanged();
    void canAddServoChanged();
    void availableIconsChanged();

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
