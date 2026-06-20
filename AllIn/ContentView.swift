import SwiftUI
import Charts

private struct AppearAnimation: ViewModifier {
    let appeared: Bool
    let delay: Double

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 14)
            .animation(.easeOut(duration: 0.45).delay(delay), value: appeared)
    }
}

private extension View {
    func appearAnimation(_ appeared: Bool, delay: Double) -> some View {
        modifier(AppearAnimation(appeared: appeared, delay: delay))
    }
}

struct ContentView: View {
    @StateObject private var vm = BatteryViewModel()
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                topBar
                if let s = vm.current {
                    heroRing(s)
                        .appearAnimation(appeared, delay: 0.05)
                    cyclesComparison(s)
                        .appearAnimation(appeared, delay: 0.1)
                    statGrid(s)
                    healthChart
                        .appearAnimation(appeared, delay: 0.05 + Double(statCardCount(s)) * 0.05 + 0.1)
                } else {
                    ProgressView()
                        .padding(.top, 80)
                    Text("Leyendo datos de la batería…")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(24)
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            appeared = true
        }
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 10) {
                Image("PetroxLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 34, height: 34)
                Text("Diagnóstico avanzado de batería")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let s = vm.current {
                Menu {
                    Button("Exportar CSV") {
                        ExportService.exportCSV(history: vm.history)
                    }
                    Button("Exportar PDF") {
                        ExportService.exportPDF(current: s, history: vm.history)
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .menuStyle(.borderlessButton)
                .frame(width: 28)
                .help("Exportar historial")
            }
            Button {
                withAnimation(.easeInOut) { vm.refresh() }
            } label: {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.bordered)
            .help("Actualizar ahora")
        }
    }

    // MARK: - Hero: anillo circular grande con el %

    private func heroRing(_ s: BatterySnapshot) -> some View {
        let color = batteryLevelColor(s.percentage)
        return VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.08), lineWidth: 16)

                Circle()
                    .trim(from: 0, to: CGFloat(s.percentage) / 100)
                    .stroke(
                        AngularGradient(colors: [color.opacity(0.5), color], center: .center),
                        style: StrokeStyle(lineWidth: 16, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.6), value: s.percentage)

                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        Text("\(s.percentage)")
                            .font(.system(size: 52, weight: .bold, design: .rounded))
                        Text("%")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                            .offset(y: 6)
                    }
                    if s.isCharging {
                        Label("Cargando", systemImage: "bolt.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(color)
                    } else {
                        Text(s.isFullyCharged ? "Completa" : "Descargando")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 180, height: 180)
        }
        .padding(.top, 4)
    }

    private func batteryLevelColor(_ percentage: Int) -> Color {
        percentage < 20 ? .red : .green
    }

    // MARK: - Comparativa de ciclos vs vida útil típica de diseño

    private let typicalCycleLife = 1000

    private func cyclesComparison(_ s: BatterySnapshot) -> some View {
        let ratio = min(1.0, Double(s.cycleCount) / Double(typicalCycleLife))
        let color = cyclesColor(ratio)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Ciclos vs vida útil típica", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Text("\(s.cycleCount) / ~\(typicalCycleLife)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(color)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.primary.opacity(0.08))
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color)
                        .frame(width: max(6, geo.size.width * ratio))
                        .animation(.easeInOut(duration: 0.6), value: ratio)
                }
            }
            .frame(height: 12)

            Text("Apple estima que las baterías mantienen ~80% de su capacidad original tras unos \(typicalCycleLife) ciclos de carga. Es una referencia de diseño, no un límite de garantía.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.primary.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private func cyclesColor(_ ratio: Double) -> Color {
        if ratio < 0.5 { return .green }
        if ratio < 0.85 { return .yellow }
        return .red
    }

    // MARK: - Grid de estadísticas con icono por tarjeta

    private func statCardCount(_ s: BatterySnapshot) -> Int {
        s.adapterWatts != nil ? 11 : 10
    }

    private func statGrid(_ s: BatterySnapshot) -> some View {
        let baseDelay = 0.15
        let step = 0.05
        var index = 0
        func nextDelay() -> Double {
            let d = baseDelay + Double(index) * step
            index += 1
            return d
        }

        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            statCard("Conectado a la corriente", s.externalConnected ? "Sí" : "No", icon: "powerplug.fill", color: s.externalConnected ? .green : .primary)
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Ciclos de carga", "\(s.cycleCount)", icon: "arrow.triangle.2.circlepath")
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Salud de la batería", String(format: "%.1f%%", s.healthPercent), icon: "heart.fill", color: healthColor(s.healthPercent))
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Capacidad diseño", "\(s.designCapacity) mAh", icon: "shippingbox.fill")
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Capacidad máxima actual", "\(s.maxCapacity) mAh", icon: "battery.100")
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Capacidad ahora", "\(s.currentCapacity) mAh", icon: "bolt.batteryblock.fill")
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Temperatura", String(format: "%.1f °C", s.temperatureCelsius), icon: "thermometer.medium", color: vm.thermalColor)
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Voltaje", String(format: "%.2f V", s.voltageVolts), icon: "bolt.fill")
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Corriente", "\(s.amperageMilliamps) mA", icon: "waveform.path.ecg")
                .appearAnimation(appeared, delay: nextDelay())
            statCard("Consumo / carga", String(format: "%.1f W", s.wattsNow), icon: "flame.fill")
                .appearAnimation(appeared, delay: nextDelay())
            if let watts = s.adapterWatts {
                statCard("Cargador detectado", String(format: "%.0f W", watts), icon: "cable.connector")
                    .appearAnimation(appeared, delay: nextDelay())
            }
        }
    }

    private func healthColor(_ health: Double) -> Color {
        if health >= 80 { return .green }
        if health >= 60 { return .yellow }
        return .red
    }

    private func statCard(_ title: String, _ value: String, icon: String, color: Color = .primary) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 22, height: 22)
                    .background(color.opacity(0.15))
                    .clipShape(Circle())
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .tracking(0.4)
                    .lineLimit(1)
            }
            Text(value)
                .font(.system(size: 19, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.primary.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    // MARK: - Gráfico de salud con área rellena

    private var healthChart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Evolución de la salud", systemImage: "chart.line.uptrend.xyaxis")
                .font(.system(size: 14, weight: .semibold))
            Chart(vm.history) { snap in
                AreaMark(
                    x: .value("Fecha", snap.date),
                    y: .value("Salud", snap.healthPercent)
                )
                .foregroundStyle(
                    LinearGradient(colors: [Color.purple.opacity(0.35), Color.purple.opacity(0)], startPoint: .top, endPoint: .bottom)
                )
                LineMark(
                    x: .value("Fecha", snap.date),
                    y: .value("Salud", snap.healthPercent)
                )
                .foregroundStyle(Color.purple)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
            }
            .frame(height: 180)
            .chartYScale(domain: 0...100)
            .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.primary.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }
}
