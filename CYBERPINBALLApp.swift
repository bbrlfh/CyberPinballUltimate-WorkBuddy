import Foundation
import SwiftUI

@main
struct CYBERPINBALLApp: App {
    init() {
        CrashDiagnostics.install()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
