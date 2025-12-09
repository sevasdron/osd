#pragma once

#include <QtCore/QObject>
#include <QtCore/QList>
#include <QtCore/QString>
#include <QtCore/QSettings>
#include <QtCore/QLoggingCategory>
#include <QtGui/QImage>

Q_DECLARE_LOGGING_CATEGORY(OSDSettingsManagerLog)

/// Конфигурация одного сервопривода
struct ServoConfig {
    int index = -1;             // Индекс серво (0-5)
    int channel = 5;            // MAVLink канал (1-16)
    QString label = "";         // Название серво
    QString iconReady = "";     // Путь к иконке "ready"
    QString iconUsed = "";      // Путь к иконке "used"
    bool showOnMain = false;    // Отображать на главном экране
    bool currentState = false;  // Текущее состояние: false = ready, true = used
    int pwmMin = 1000;          // PWM значение для состояния READY
    int pwmMax = 2000;          // PWM значение для состояния USED
};

/// Информация об иконке
struct IconInfo {
    QString name = "";               // Имя файла
    QString path = "";               // Полный путь к файлу
    QImage preview;                  // Превью 64x64 (пустое если не загружено)
};

/// Менеджер настроек OSD плагина
///
/// Управляет конфигурацией сервоприводов, иконками и глобальными настройками.
/// Все данные сохраняются в QSettings группе "OSDPlugin".
class OSDSettingsManager : public QObject
{
    Q_OBJECT
    
    Q_PROPERTY(bool safetyLockEnabled READ getSafetyLockEnabled WRITE setSafetyLockEnabled NOTIFY safetyLockEnabledChanged)

public:
    explicit OSDSettingsManager(QObject *parent = nullptr);
    ~OSDSettingsManager() override;

    // === Управление сервоприводами ===
    
    /// Получить список всех сконфигурированных сервоприводов (до 6)
    QList<ServoConfig> getServoConfigs() const;
    
    /// Получить конфиг конкретного серво по индексу (0-5)
    ServoConfig getServoConfig(int index) const;
    
    /// Сохранить конфиг серво (создаёт новый если не существует)
    /// @return true если успешно сохранено
    bool setServoConfig(int index, const ServoConfig& config);
    
    /// Удалить серво по индексу
    void deleteServo(int index);
    
    /// Количество сконфигурированных сервоприводов
    int servoCount() const { return _servos.count(); }

    // === Управление иконками ===
    
    /// Получить список всех загруженных иконок (до 20)
    QList<IconInfo> getIcons() const { return _icons; }
    
    /// Добавить иконку из файла
    /// @param filePath Путь к файлу изображения
    /// @return true если успешно добавлено
    bool addIcon(const QString& filePath);
    
    /// Удалить иконку по имени
    void deleteIcon(const QString& name);
    
    /// Количество загруженных иконок
    int iconCount() const { return _icons.count(); }

    // === Глобальные настройки ===
    
    /// Получить путь к иконке по умолчанию для "ready"
    QString getDefaultIconReady() const { return _defaultIconReady; }
    
    /// Получить путь к иконке по умолчанию для "used"
    QString getDefaultIconUsed() const { return _defaultIconUsed; }
    
    /// Установить иконки по умолчанию
    void setDefaultIcons(const QString& ready, const QString& used);
    
    /// Включён ли safety lock
    bool getSafetyLockEnabled() const { return _safetyLockEnabled; }
    
    /// Включить/выключить safety lock
    void setSafetyLockEnabled(bool enabled);
    
    /// Получить путь к иконке замка
    /// @param locked true для закрытого замка, false для открытого
    QString getLockIcon(bool locked) const;

signals:
    void servoConfigsChanged();
    void iconsChanged();
    void safetyLockEnabledChanged();

private:
    void _loadSettings();
    void _saveSettings();
    void _loadServos();
    void _saveServos();
    void _loadIcons();
    void _saveIcons();
    QImage _loadImagePreview(const QString& path);

    QSettings* _settings = nullptr;
    QList<ServoConfig> _servos;
    QList<IconInfo> _icons;
    
    QString _defaultIconReady;
    QString _defaultIconUsed;
    bool _safetyLockEnabled = false;

    static constexpr int MAX_SERVOS = 6;
    static constexpr int MAX_ICONS = 20;
    static constexpr const char* SETTINGS_GROUP = "OSDPlugin";
};
