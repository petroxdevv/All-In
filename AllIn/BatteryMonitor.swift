import Foundation
import IOKit
import IOKit.ps

struct BatterySnapshot: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let percentage: Int
    let isCharging: Bool
    let isFullyCharged: Bool
    let externalConnected: Bool
    let cycleCount: Int
    let designCapacity: Int      // mAh
    let maxCapacity: Int         // mAh (current full-charge capacity)
    let currentCapacity: Int     // mAh (right now)
    let temperatureCelsius: Double
    let voltageVolts: Double
    let amperageMilliamps: Int   // negative = discharging, positive = charging
    let adapterWatts: Double?

    var healthPercent: Double {
        guard designCapacity > 0 else { return 0 }
        // El propio firmware a veces reporta MaxCapacity ligeramente por encima
        // de DesignCapacity (ruido de calibración) — no tiene sentido superar el 100%.
        return min(100, (Double(maxCapacity) / Double(designCapacity)) * 100)
    }

    var wattsNow: Double {
        abs(Double(amperageMilliamps) / 1000.0 * voltageVolts)
    }
}

final class BatteryMonitor {
    static func read() -> BatterySnapshot? {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }

        var propsRef: Unmanaged<CFMutableDictionary>?
        let result = IORegistryEntryCreateCFProperties(service, &propsRef, kCFAllocatorDefault, 0)
        guard result == kIOReturnSuccess, let propsRef else { return nil }
        let props = propsRef.takeRetainedValue() as NSDictionary

        func int(_ key: String) -> Int { (props[key] as? Int) ?? 0 }
        func bool(_ key: String) -> Bool { (props[key] as? Bool) ?? false }

        // On Apple Silicon, CurrentCapacity/MaxCapacity are already percentages (0-100).
        // The real mAh values live under the "Apple Raw" keys.
        let percentageReported = int("CurrentCapacity")
        let rawCurrentCapacity = int("AppleRawCurrentCapacity")
        let rawMaxCapacity = int("AppleRawMaxCapacity")
        let currentCapacity = rawCurrentCapacity > 0 ? rawCurrentCapacity : int("CurrentCapacity")
        let maxCapacity = rawMaxCapacity > 0 ? rawMaxCapacity : int("MaxCapacity")
        let designCapacity = int("DesignCapacity")
        let cycleCount = int("CycleCount")
        let isCharging = bool("IsCharging")
        let isFullyCharged = bool("FullyCharged")
        let externalConnected = bool("ExternalConnected")

        // Temperature comes in centi-Celsius (e.g. 3050 = 30.50°C)
        let rawTemp = int("Temperature")
        let temperatureCelsius = Double(rawTemp) / 100.0

        let voltageMillivolts = int("Voltage")
        let voltageVolts = Double(voltageMillivolts) / 1000.0

        let amperageMilliamps = int("InstantAmperage") != 0 ? int("InstantAmperage") : int("Amperage")

        var adapterWatts: Double? = nil
        if let adapterDetails = props["AdapterDetails"] as? NSDictionary,
           let watts = adapterDetails["Watts"] as? Int {
            adapterWatts = Double(watts)
        }

        let percentage = percentageReported

        return BatterySnapshot(
            date: Date(),
            percentage: percentage,
            isCharging: isCharging,
            isFullyCharged: isFullyCharged,
            externalConnected: externalConnected,
            cycleCount: cycleCount,
            designCapacity: designCapacity,
            maxCapacity: maxCapacity,
            currentCapacity: currentCapacity,
            temperatureCelsius: temperatureCelsius,
            voltageVolts: voltageVolts,
            amperageMilliamps: amperageMilliamps,
            adapterWatts: adapterWatts
        )
    }
}
