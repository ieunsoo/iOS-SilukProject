import SwiftUI

@main
struct SilukApp: App {
    @AppStorage(FaceTrackingViewModel.hasLaunchedBeforeKey) private var hasLaunchedBefore = false

    var body: some Scene {
        WindowGroup {
            Group {
                if hasLaunchedBefore {
                    MainView()
                } else {
                    TrainingView()
                        .preferredColorScheme(.light)
                }
            }
            .animation(.easeInOut(duration: 0.35), value: hasLaunchedBefore)
        }
    }
}
