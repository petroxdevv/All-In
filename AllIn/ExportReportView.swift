import SwiftUI
import Charts

struct ExportReportView: View {
    let current: BatterySnapshot
    let history: [BatterySnapshot]

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            Divider()
            statsTable
            Divider()
            chart
            Spacer()
            footer
        }
        .padding(32)
        .frame(width: 595, height: 842, alignment: .top)
        .background(Color.white)
        .foregroundStyle(Color.black)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("All In — Informe de batería")
                .font(.system(size: 22, weight: .bold, design: .rounded))
            Text("Generado el \(dateFormatter.string(from: Date()))")
                .font(.system(size: 11))
                .foregroundStyle(Color.gray)
        }
    }

    private var statsTable: some View {
        VStack(alignment: .leading, spacing: 8) {
            row("Porcentaje actual", "\(current.percentage)%")
            row("Estado", current.isCharging ? "Cargando" : (current.isFullyCharged ? "Completa" : "Descargando"))
            row("Conectado a la corriente", current.externalConnected ? "Sí" : "No")
            row("Ciclos de carga", "\(current.cycleCount)")
            row("Salud de la batería", String(format: "%.1f%%", current.healthPercent))
            row("Capacidad de diseño", "\(current.designCapacity) mAh")
            row("Capacidad máxima actual", "\(current.maxCapacity) mAh")
            row("Capacidad ahora", "\(current.currentCapacity) mAh")
            row("Temperatura", String(format: "%.1f °C", current.temperatureCelsius))
            row("Voltaje", String(format: "%.2f V", current.voltageVolts))
            row("Corriente", "\(current.amperageMilliamps) mA")
            row("Consumo / carga", String(format: "%.1f W", current.wattsNow))
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(Color.gray)
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .semibold))
        }
    }

    private var chart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Evolución de la salud (%)")
                .font(.system(size: 13, weight: .semibold))
            Chart(history) { snap in
                LineMark(
                    x: .value("Fecha", snap.date),
                    y: .value("Salud", snap.healthPercent)
                )
                .foregroundStyle(Color.purple)
            }
            .frame(height: 160)
            .chartYScale(domain: 0...100)
        }
    }

    private var footer: some View {
        Text("Generado con All In — petroxdev")
            .font(.system(size: 9))
            .foregroundStyle(Color.gray)
    }
}
