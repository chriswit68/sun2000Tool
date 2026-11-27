#include "telemetry_derivation.hpp"

#include <cmath>
#include <iostream>
#include <limits>
#include <optional>
#include <stdexcept>
#include <string>

namespace {

void expect_value(const std::optional<double>& actual, double expected,
                  const std::string& label) {
    if (!actual || *actual != expected) {
        throw std::runtime_error(label + ": unerwarteter Hausverbrauch.");
    }
}

void test_house_consumption() {
    using sun2000::house_consumption_w;

    // PV-Erzeugung 3000 W, davon 500 W ins Netz: 2500 W Hausverbrauch.
    expect_value(house_consumption_w(3000.0, 500.0), 2500.0, "Einspeisung");

    // Netzbezug 800 W zusaetzlich zur PV-Erzeugung: 3800 W Hausverbrauch.
    expect_value(house_consumption_w(3000.0, -800.0), 3800.0, "Netzbezug");

    // Nachts ohne PV: der volle Bezug fliesst in den Hausverbrauch.
    expect_value(house_consumption_w(0.0, -450.0), 450.0, "Nachtbezug");

    if (house_consumption_w(std::nullopt, -450.0) ||
        house_consumption_w(3000.0, std::nullopt) ||
        house_consumption_w(std::nullopt, std::nullopt)) {
        throw std::runtime_error(
            "Fehlende Poll-Werte duerfen keinen Hausverbrauch erzeugen.");
    }

    const double nan = std::numeric_limits<double>::quiet_NaN();
    if (house_consumption_w(nan, -450.0) ||
        house_consumption_w(3000.0, nan)) {
        throw std::runtime_error("Nicht-endliche Werte wurden akzeptiert.");
    }
}

}  // namespace

int main() {
    try {
        test_house_consumption();
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
    return 0;
}
