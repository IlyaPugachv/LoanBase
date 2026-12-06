import Foundation

enum PreviewDemoData {
    static func enable() {
        UserDefaults.standard.set(true, forKey: "demoDataEnabled")
    }
}
