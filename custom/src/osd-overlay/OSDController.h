#pragma once

#include <QtCore/QObject>

class Vehicle;  // forward declaration

class OSDController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool connected READ connected NOTIFY connectedChanged)

public:
    explicit OSDController(QObject* parent = nullptr);

    bool connected() const;

    /// index: номер сервопривода (1..5)
    /// pwm: значение в мкс (например 1000–2000)
    Q_INVOKABLE void setServo(int index, double pwm);

    /// Тестовая последовательность (опционально)
    Q_INVOKABLE void testPattern();

signals:
    void connectedChanged();

private:
    Vehicle* _activeVehicle() const;
    void     _hookActiveVehicleSignals();
};
