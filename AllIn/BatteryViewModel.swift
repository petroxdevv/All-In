import Foundation
import SwiftUI

@MainActor
final class BatteryViewModel: ObservableObject {
    @Published var current: BatterySnapshot?
    @Published var history: [BatterySnapshot] = []

    private let store = BatteryHistoryStore()
    private var timer: Timer?

    init() {
        history = store.load()
        refresh()
        startTimer()

        NotificationCenter.default.addObserver(self, selector: #selector(handleOcclusionChange), name: NSWindow.didChangeOcclusionStateNotification, object: nil)
    }

    private func startTimer() {
        timer?.invalidate()
        // App de "abrir, mirar, cerrar" — no hace falta refrescar más rápido que esto.
        timer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    @objc private func handleOcclusionChange(_ note: Notification) {
        guard let window = note.object as? NSWindow else { return }
        if window.occlusionState.contains(.visible) {
            refresh()
            startTimer()
        } else {
            // Ventana minimizada u oculta: no merece la pena seguir leyendo IOKit.
            timer?.invalidate()
        }
    }

    func refresh() {
        guard let snapshot = BatteryMonitor.read() else { return }
        current = snapshot
        history.append(snapshot)
        store.append(snapshot)
    }

    var thermalColor: Color {
        guard let t = current?.temperatureCelsius else { return .white }
        if t < 35 { return .white }
        if t < 40 { return .yellow }
        if t < 45 { return .orange }
        return .red
    }
}
