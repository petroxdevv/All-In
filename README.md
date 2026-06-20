# All In

App nativa de macOS para diagnóstico avanzado de la batería del Mac.

Muestra en una sola ventana datos que **no aparecen en Ajustes del Sistema**:

- Ciclos de carga exactos
- Capacidad de diseño vs capacidad máxima actual (mAh) y salud real (%)
- Temperatura, voltaje y corriente instantánea
- Vatios de consumo/carga y del cargador conectado (cuando está disponible)
- Histórico de salud de la batería con gráfico de evolución
- Comparativa de ciclos frente a la vida útil típica de diseño (~1000 ciclos)
- Exportación del historial a CSV y de un informe a PDF

## Funcionamiento

Es una app de "abrir, mirar, cerrar": se actualiza cada 30s mientras está abierta y visible,
se pausa si minimizas la ventana, y termina el proceso al cerrarla — no se queda en segundo plano.

## Requisitos

- macOS 14+
- Apple Silicon o Intel
- Xcode 15+ para compilar

## Instalación

1. Clona el repositorio
2. Abre `AllIn.xcodeproj` con Xcode
3. Compila y ejecuta (⌘R), o genera un build de Release y cópialo a `/Applications`

## Licencia

MIT
