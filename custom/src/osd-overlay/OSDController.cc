#include "OSDController.h"
#include "QGCApplication.h"
#include "MultiVehicleManager.h"
#include "Vehicle.h"

#include <QtCore/QDebug>

OSDController::OSDController(QObject* parent)
    : QObject(parent)
{
    _hookActiveVehicleSignals();
}

void OSDController::_hookActiveVehicleSignals()
{
    auto* mgr = MultiVehicleManager::instance();
    if (!mgr) {
        return;
    }

    // Следим за сменой активного аппарата, чтобы обновлять connected
    connect(mgr, &MultiVehicleManager::activeVehicleChanged,
            this, &OSDController::connectedChanged);

    // Дернуть connectedChanged сразу
    emit connectedChanged();
}

Vehicle* OSDController::_activeVehicle() const
{
    auto* mgr = MultiVehicleManager::instance();
    if (!mgr) {
        return nullptr;
    }

    return mgr->activeVehicle();
}

bool OSDController::connected() const
{
    return _activeVehicle() != nullptr;
}

void OSDController::setServo(int index, double pwm)
{
    Vehicle* v = _activeVehicle();
    if (!v) {
        qDebug() << "OSDController::setServo - No active vehicle";
        return;
    }

    // Простейшая защита от мусора
    if (index < 1 || index > 5) {
        qDebug() << "OSDController::setServo - Invalid index:" << index;
        return;
    }

    // Диапазон PWM (на свой вкус, можно вынести в настройки)
    if (pwm < 800.0 || pwm > 2200.0) {
        qDebug() << "OSDController::setServo - Invalid PWM:" << pwm;
        return;
    }

    qDebug() << "OSDController::setServo - Servo:" << index << "PWM:" << pwm;

    // TODO: здесь реальная отправка MAVLink-команды.
    // В QGC обычно используется Vehicle::sendMavCommand(...) или sendMavCommandInt(...).
    //
    // Пример (псевдокод, сигнатуру подгони под свою версию Vehicle):
    //
    // v->sendMavCommand(
    //     MAV_COMP_ID_AUTOPILOT1,
    //     MAV_CMD_DO_SET_SERVO,
    //     true,             // showError
    //     index,            // param1: servo number
    //     pwm,              // param2: PWM value
    //     0, 0, 0, 0, 0     // остальные параметры не используются
    // );
}

void OSDController::testPattern()
{
    qDebug() << "OSDController::testPattern - запуск тестового паттерна";
    
    // TODO: простой пример "пробежки" по 5 сервам
    for (int i = 1; i <= 5; i++) {
        setServo(i, 1500.0);
    }
}
