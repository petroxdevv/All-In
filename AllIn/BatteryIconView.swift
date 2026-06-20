import SwiftUI

struct BatteryIconView: View {
    let percentage: Int
    let isCharging: Bool
    var color: Color = .white

    private let bodyCornerRadius: CGFloat = 5

    var body: some View {
        GeometryReader { geo in
            let bumpWidth = geo.size.width * 0.06
            let bodyWidth = geo.size.width - bumpWidth - 2
            let inset: CGFloat = 3
            let fillMaxWidth = bodyWidth - inset * 2
            let fillWidth = max(2, fillMaxWidth * CGFloat(min(max(percentage, 0), 100)) / 100)

            ZStack(alignment: .leading) {
                // Cuerpo de la pila
                RoundedRectangle(cornerRadius: bodyCornerRadius)
                    .strokeBorder(Color.primary.opacity(0.55), lineWidth: 1.5)
                    .frame(width: bodyWidth, height: geo.size.height)

                // Relleno según el porcentaje
                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(width: fillWidth, height: geo.size.height - inset * 2)
                    .padding(.leading, inset)

                // Porcentaje centrado — con contorno para que se lea
                // tanto sobre el relleno blanco como sobre el fondo negro.
                outlinedText("\(percentage)%")
                    .frame(width: bodyWidth, height: geo.size.height)

                // Rayo si está cargando
                if isCharging {
                    outlinedIcon("bolt.fill")
                        .frame(width: bodyWidth, height: geo.size.height)
                        .offset(x: bodyWidth * 0.32)
                }

                // Terminal (positivo) de la pila
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.primary.opacity(0.55))
                    .frame(width: bumpWidth, height: geo.size.height * 0.4)
                    .offset(x: bodyWidth + 2)
            }
        }
    }

    @ViewBuilder
    private func outlinedText(_ string: String) -> some View {
        let font = Font.system(size: 11, weight: .bold, design: .rounded)
        ZStack {
            ForEach([CGSize(width: -1, height: 0), CGSize(width: 1, height: 0),
                     CGSize(width: 0, height: -1), CGSize(width: 0, height: 1)], id: \.self) { offset in
                Text(string).font(font).foregroundStyle(.black)
                    .offset(offset)
            }
            Text(string).font(font).foregroundStyle(.white)
        }
    }

    @ViewBuilder
    private func outlinedIcon(_ systemName: String) -> some View {
        ZStack {
            ForEach([CGSize(width: -1, height: 0), CGSize(width: 1, height: 0),
                     CGSize(width: 0, height: -1), CGSize(width: 0, height: 1)], id: \.self) { offset in
                Image(systemName: systemName).font(.system(size: 9)).foregroundStyle(.black)
                    .offset(offset)
            }
            Image(systemName: systemName).font(.system(size: 9)).foregroundStyle(.white)
        }
    }
}
