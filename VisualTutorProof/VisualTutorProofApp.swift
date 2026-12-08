import MWDATCore
import SwiftUI

@main
struct VisualTutorProofApp: App {
    init() {
        do {
            try Wearables.configure()
        } catch {
            NSLog("[VisualTutor] DAT configuration failed: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    Task {
                        _ = try? await Wearables.shared.handleUrl(url)
                    }
                }
        }
    }
}
