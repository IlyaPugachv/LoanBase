# Package Integration

Replace placeholders in `SceneDelegate.swift`:
- `AppURL`
- `FlowID`
- `ApplicationID`
- `APP_STORE_ID`
- `APPS_FLYER_DEV_KEY`

Add the following to your `App` entry point (adjust `ContentView()` to your root view):

```swift
import SwiftUI
import UIKit
import JinjoyDataLibrary

@main
struct JinjoyApp: App {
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

                            let response = await handleJinjoyJinjoyDataLibrary.shared.handleJinjoyupdateStatus(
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
```
