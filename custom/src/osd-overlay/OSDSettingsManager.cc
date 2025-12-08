#include "OSDSettingsManager.h"

#include <QtCore/QDebug>
#include <QtCore/QFile>
#include <QtCore/QFileInfo>
#include <QtCore/QStandardPaths>
#include <QtGui/QImageReader>

Q_LOGGING_CATEGORY(OSDSettingsManagerLog, "OSD.SettingsManager")

OSDSettingsManager::OSDSettingsManager(QObject *parent)
    : QObject(parent)
    , _settings(new QSettings(this))
{
    qCDebug(OSDSettingsManagerLog) << "Initializing OSD Settings Manager";
    
    // Загрузка настроек из QSettings
    _loadSettings();
    
    // Если настройки пустые - создаём тестовые данные для проверки UI
    if (_servos.isEmpty()) {
        qCDebug(OSDSettingsManagerLog) << "Creating default test servo";
        ServoConfig testServo;
        testServo.index = 0;
        testServo.channel = 5;
        testServo.label = "Test Servo";
        testServo.iconReady = "qrc:/Custom/osd/i_ready.png";
        testServo.iconUsed = "qrc:/Custom/osd/i_none.png";
        testServo.showOnMain = true;
        testServo.currentState = false;
        setServoConfig(0, testServo);
        
        // Включаем safety lock для проверки
        setSafetyLockEnabled(true);
    }
}

OSDSettingsManager::~OSDSettingsManager()
{
    qCDebug(OSDSettingsManagerLog) << "Destroying OSD Settings Manager";
}

// ============================================================================
// Управление сервоприводами
// ============================================================================

QList<ServoConfig> OSDSettingsManager::getServoConfigs() const
{
    return _servos;
}

ServoConfig OSDSettingsManager::getServoConfig(int index) const
{
    if (index < 0 || index >= _servos.count()) {
        qCWarning(OSDSettingsManagerLog) << "Invalid servo index:" << index;
        return ServoConfig();
    }
    return _servos.at(index);
}

bool OSDSettingsManager::setServoConfig(int index, const ServoConfig& config)
{
    if (index < 0 || index >= MAX_SERVOS) {
        qCWarning(OSDSettingsManagerLog) << "Invalid servo index:" << index;
        return false;
    }
    
    // Валидация
    if (config.channel < 1 || config.channel > 16) {
        qCWarning(OSDSettingsManagerLog) << "Invalid channel:" << config.channel;
        return false;
    }
    
    // Создаём новый если не существует
    while (_servos.count() <= index) {
        ServoConfig empty;
        empty.index = _servos.count();
        _servos.append(empty);
    }
    
    // Обновляем индекс
    ServoConfig updated = config;
    updated.index = index;
    
    _servos[index] = updated;
    _saveServos();
    
    emit servoConfigsChanged();
    return true;
}

void OSDSettingsManager::deleteServo(int index)
{
    if (index < 0 || index >= _servos.count()) {
        qCWarning(OSDSettingsManagerLog) << "Invalid servo index:" << index;
        return;
    }
    
    _servos.removeAt(index);
    
    // Переиндексация
    for (int i = 0; i < _servos.count(); ++i) {
        _servos[i].index = i;
    }
    
    _saveServos();
    emit servoConfigsChanged();
}

// ============================================================================
// Управление иконками
// ============================================================================

bool OSDSettingsManager::addIcon(const QString& filePath)
{
    if (_icons.count() >= MAX_ICONS) {
        qCWarning(OSDSettingsManagerLog) << "Maximum icons limit reached:" << MAX_ICONS;
        return false;
    }
    
    QFileInfo fileInfo(filePath);
    if (!fileInfo.exists() || !fileInfo.isFile()) {
        qCWarning(OSDSettingsManagerLog) << "File does not exist:" << filePath;
        return false;
    }
    
    // Проверка что уже не добавлена
    QString name = fileInfo.fileName();
    for (const auto& icon : _icons) {
        if (icon.name == name) {
            qCWarning(OSDSettingsManagerLog) << "Icon already exists:" << name;
            return false;
        }
    }
    
    // Загрузка превью
    QImage preview = _loadImagePreview(filePath);
    if (preview.isNull()) {
        qCWarning(OSDSettingsManagerLog) << "Failed to load image:" << filePath;
        return false;
    }
    
    IconInfo info;
    info.name = name;
    info.path = filePath;
    info.preview = preview;
    
    _icons.append(info);
    _saveIcons();
    
    emit iconsChanged();
    return true;
}

void OSDSettingsManager::deleteIcon(const QString& name)
{
    for (int i = 0; i < _icons.count(); ++i) {
        if (_icons[i].name == name) {
            _icons.removeAt(i);
            _saveIcons();
            emit iconsChanged();
            return;
        }
    }
    
    qCWarning(OSDSettingsManagerLog) << "Icon not found:" << name;
}

// ============================================================================
// Глобальные настройки
// ============================================================================

void OSDSettingsManager::setDefaultIcons(const QString& ready, const QString& used)
{
    _defaultIconReady = ready;
    _defaultIconUsed = used;
    
    _settings->beginGroup(SETTINGS_GROUP);
    _settings->setValue("defaultIconReady", ready);
    _settings->setValue("defaultIconUsed", used);
    _settings->endGroup();
    _settings->sync();
}

void OSDSettingsManager::setSafetyLockEnabled(bool enabled)
{
    if (_safetyLockEnabled != enabled) {
        _safetyLockEnabled = enabled;
        
        _settings->beginGroup(SETTINGS_GROUP);
        _settings->setValue("safetyLockEnabled", enabled);
        _settings->endGroup();
        _settings->sync();
        
        emit safetyLockEnabledChanged();
    }
}

QString OSDSettingsManager::getLockIcon(bool locked) const
{
    return locked 
        ? "qrc:/Custom/osd/lock_closed.png" 
        : "qrc:/Custom/osd/lock_open.png";
}

// ============================================================================
// Приватные методы - Загрузка/сохранение
// ============================================================================

void OSDSettingsManager::_loadSettings()
{
    _settings->beginGroup(SETTINGS_GROUP);
    
    _defaultIconReady = _settings->value("defaultIconReady", "qrc:/Custom/osd/i_ready.png").toString();
    _defaultIconUsed = _settings->value("defaultIconUsed", "qrc:/Custom/osd/i_none.png").toString();
    _safetyLockEnabled = _settings->value("safetyLockEnabled", false).toBool();
    
    _settings->endGroup();
    
    _loadServos();
    _loadIcons();
}

void OSDSettingsManager::_saveSettings()
{
    _saveServos();
    _saveIcons();
}

void OSDSettingsManager::_loadServos()
{
    _servos.clear();
    
    _settings->beginGroup(SETTINGS_GROUP);
    int count = _settings->beginReadArray("servos");
    
    for (int i = 0; i < count && i < MAX_SERVOS; ++i) {
        _settings->setArrayIndex(i);
        
        ServoConfig config;
        config.index = i;
        config.channel = _settings->value("channel", 1).toInt();
        config.label = _settings->value("label", QString("Servo %1").arg(i + 1)).toString();
        config.iconReady = _settings->value("iconReady", _defaultIconReady).toString();
        config.iconUsed = _settings->value("iconUsed", _defaultIconUsed).toString();
        config.showOnMain = _settings->value("showOnMain", false).toBool();
        config.currentState = _settings->value("currentState", false).toBool();
        
        _servos.append(config);
    }
    
    _settings->endArray();
    _settings->endGroup();
    
    qCDebug(OSDSettingsManagerLog) << "Loaded" << _servos.count() << "servos";
}

void OSDSettingsManager::_saveServos()
{
    _settings->beginGroup(SETTINGS_GROUP);
    _settings->beginWriteArray("servos");
    
    for (int i = 0; i < _servos.count(); ++i) {
        _settings->setArrayIndex(i);
        const ServoConfig& config = _servos[i];
        
        _settings->setValue("channel", config.channel);
        _settings->setValue("label", config.label);
        _settings->setValue("iconReady", config.iconReady);
        _settings->setValue("iconUsed", config.iconUsed);
        _settings->setValue("showOnMain", config.showOnMain);
        _settings->setValue("currentState", config.currentState);
    }
    
    _settings->endArray();
    _settings->endGroup();
    _settings->sync();
    
    qCDebug(OSDSettingsManagerLog) << "Saved" << _servos.count() << "servos";
}

void OSDSettingsManager::_loadIcons()
{
    _icons.clear();
    
    _settings->beginGroup(SETTINGS_GROUP);
    QStringList iconPaths = _settings->value("iconPaths").toStringList();
    _settings->endGroup();
    
    for (const QString& path : iconPaths) {
        QFileInfo fileInfo(path);
        if (!fileInfo.exists()) {
            qCWarning(OSDSettingsManagerLog) << "Icon file not found, skipping:" << path;
            continue;
        }
        
        IconInfo info;
        info.name = fileInfo.fileName();
        info.path = path;
        info.preview = _loadImagePreview(path);
        
        _icons.append(info);
    }
    
    qCDebug(OSDSettingsManagerLog) << "Loaded" << _icons.count() << "icons";
}

void OSDSettingsManager::_saveIcons()
{
    QStringList iconPaths;
    for (const IconInfo& info : _icons) {
        iconPaths.append(info.path);
    }
    
    _settings->beginGroup(SETTINGS_GROUP);
    _settings->setValue("iconPaths", iconPaths);
    _settings->endGroup();
    _settings->sync();
    
    qCDebug(OSDSettingsManagerLog) << "Saved" << _icons.count() << "icon paths";
}

QImage OSDSettingsManager::_loadImagePreview(const QString& path)
{
    QImageReader reader(path);
    reader.setScaledSize(QSize(64, 64));
    
    QImage image = reader.read();
    if (image.isNull()) {
        qCWarning(OSDSettingsManagerLog) << "Failed to load image:" << path 
                                          << "Error:" << reader.errorString();
    }
    
    return image;
}
