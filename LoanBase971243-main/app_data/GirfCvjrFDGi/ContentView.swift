import SwiftUI

struct ContentView: View {
    private var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    var body: some View {
        if isRunningTests {
            Color.surfacePrimary.ignoresSafeArea()
        } else {
            GhostBudgetRootView()
        }
    }
}

#Preview {
    PreviewDemoData.enable()
    return ContentView()
}

