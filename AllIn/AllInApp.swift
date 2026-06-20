import SwiftUI

@main
struct AllInApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 560, minHeight: 640)
        }
        .windowResizability(.contentSize)
    }
}
