import AppKit
import SwiftUI
import UniformTypeIdentifiers

@MainActor
enum ExportService {

    // MARK: - CSV

    // Separador ";" en vez de "," — en Excel/Numbers con configuración regional
    // en español la coma ya se usa como separador decimal, y eso descoloca columnas.
    static func exportCSV(history: [BatterySnapshot]) {
        guard !history.isEmpty else { return }

        let formatter = ISO8601DateFormatter()
        let sep = ";"
        var lines = ["fecha\(sep)porcentaje\(sep)cargando\(sep)completa\(sep)conectado\(sep)ciclos\(sep)capacidad_diseno_mAh\(sep)capacidad_maxima_mAh\(sep)capacidad_actual_mAh\(sep)salud_%\(sep)temperatura_C\(sep)voltaje_V\(sep)corriente_mA\(sep)vatios"]

        for s in history {
            let row = [
                formatter.string(from: s.date),
                "\(s.percentage)",
                s.isCharging ? "1" : "0",
                s.isFullyCharged ? "1" : "0",
                s.externalConnected ? "1" : "0",
                "\(s.cycleCount)",
                "\(s.designCapacity)",
                "\(s.maxCapacity)",
                "\(s.currentCapacity)",
                String(format: "%.2f", s.healthPercent),
                String(format: "%.2f", s.temperatureCelsius),
                String(format: "%.3f", s.voltageVolts),
                "\(s.amperageMilliamps)",
                String(format: "%.2f", s.wattsNow),
            ].joined(separator: sep)
            lines.append(row)
        }

        // BOM UTF-8 para que Excel detecte bien la codificación y los acentos.
        var data = Data([0xEF, 0xBB, 0xBF])
        data.append(Data(lines.joined(separator: "\r\n").utf8))
        save(data: data, suggestedName: "AllIn-historial.csv", allowedExtension: "csv")
    }

    // MARK: - PDF

    static func exportPDF(current: BatterySnapshot, history: [BatterySnapshot]) {
        let reportView = ExportReportView(current: current, history: history)
        let renderer = ImageRenderer(content: reportView)
        renderer.scale = 2.0

        guard let cgImage = renderer.cgImage else { return }

        let pdfData = NSMutableData()
        var mediaBox = CGRect(x: 0, y: 0, width: 595, height: 842) // A4 en puntos
        guard let consumer = CGDataConsumer(data: pdfData as CFMutableData),
              let ctx = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else { return }

        ctx.beginPDFPage(nil)
        ctx.draw(cgImage, in: mediaBox)
        ctx.endPDFPage()
        ctx.closePDF()

        save(data: pdfData as Data, suggestedName: "AllIn-informe.pdf", allowedExtension: "pdf")
    }

    // MARK: - Guardado común

    private static func save(data: Data, suggestedName: String, allowedExtension: String) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = suggestedName
        if let utType = UTType(filenameExtension: allowedExtension) {
            panel.allowedContentTypes = [utType]
        }
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            try? data.write(to: url)
        }
    }
}
