import SwiftUI
import JinjoyDataLibrary

@main
struct GirfCvjrFDGiApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @AppStorage("isLauchedBefore") private var isLauchedBefore = false
    @State private var currencyConversion: String? = nil
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    if isLauchedBefore {
                        Task {
                            var appsFlyerData: [AnyHashable: Any]? = nil
                            if let jsonString = UserDefaults.standard.string(forKey: "AppsFlyerConversionDataJSON"),
                               let jsonData = jsonString.data(using: .utf8),
                               let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
                                appsFlyerData = json as [AnyHashable: Any]
                            }

                            var additionalBodyData: [AnyHashable: Any]? = nil
                            if let appsFlyerData = appsFlyerData {
                                additionalBodyData = ["appsFlyerConversionData": appsFlyerData]
                            }

                            let response = await JinjoyDataLibrary.shared.handleJinjoyupdateStatus(
                                handleJinjoyadditionalHeaders: nil,
                                handleJinjoyadditionalBodyData: additionalBodyData
                            ) {
                                DispatchQueue.main.async {
                                    AppDelegate.applicationOrientation = .allButUpsideDown
                                    UIViewController.attemptRotationToDeviceOrientation()
                                }
                            }
                            currencyConversion = response?.data?.item
                        }
                    }
                }
        }
    }
}
