#pragma once

#include <cmath>
#include <optional>

namespace sun2000 {

// Der Hausverbrauch ist die Differenz zwischen der AC-Wirkleistung des
// Wechselrichters und dem Netzaustausch am Smart Meter. Der Zaehlerwert ist
// positiv bei Einspeisung und negativ beim Bezug aus dem Netz; ein Bezug
// erhoeht damit den Hausverbrauch. Beide Eingangswerte muessen in W
// vorliegen und aus demselben Poll stammen.
//
// Die Batterie wird nicht separat beruecksichtigt: Sie ist DC-seitig an den
// Wechselrichter angebunden und damit bereits in active_power enthalten.
inline std::optional<double> house_consumption_w(
    const std::optional<double>& inverter_active_power_w,
    const std::optional<double>& meter_active_power_w) {
    if (!inverter_active_power_w || !meter_active_power_w ||
        !std::isfinite(*inverter_active_power_w) ||
        !std::isfinite(*meter_active_power_w)) {
        return std::nullopt;
    }
    return *inverter_active_power_w - *meter_active_power_w;
}

}  // namespace sun2000
