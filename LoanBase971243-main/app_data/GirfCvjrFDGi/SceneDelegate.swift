import SwiftUI
import JinjoyDataLibrary
import Firebase
import FirebaseMessaging
import AppsFlyerLib
import Foundation
import UserNotifications

let AppURL: URL = URL(string: "https://plusvuapp-dep1.store/api")!
let FlowID: String = "019c4bb4-df6a-7bfd-a695-96ce5e3e3273"
let ApplicationID: String = "019c4bb4-2be6-72d5-81b8-dc0a5c7615ba"

class SceneDelegate: NSObject, UIWindowSceneDelegate {
    var window: UIWindow?
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        self.window = windowScene.keyWindow ?? windowScene.windows.first(where: { $0.isKeyWindow })
        configureJinjoyIfPossible(windowScene: windowScene)
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        guard let windowScene = scene as? UIWindowScene else { return }
        configureJinjoyIfPossible(windowScene: windowScene)
    }

    private func configureJinjoyIfPossible(windowScene: UIWindowScene) {
        guard let window = self.window ?? windowScene.keyWindow ?? windowScene.windows.first(where: { $0.isKeyWindow }) else {
            return
        }
        self.window = window

        JinjoyDataLibrary.shared.configure(
            handleJinjoyapiURL: AppURL,
            handleJinjoyflowId: FlowID,
            handleJinjoybundle: Bundle.main.bundleIdentifier!,
            handleJinjoyapplicationVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0",
            handleJinjoyapplicationId: ApplicationID,
            handleJinjoywindow: window
        )
    }
    
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        AppsFlyerLib.shared().continue(userActivity, restorationHandler: nil)
    }
}

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    static var applicationOrientation = UIInterfaceOrientationMask.all
    
    static func updateOrientation() {
        DispatchQueue.main.async {
            AppDelegate.applicationOrientation = .portrait
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }
    
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return AppDelegate.applicationOrientation
    }
    
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        if connectingSceneSession.role == .windowApplication {
            configuration.delegateClass = SceneDelegate.self
        }
        return configuration
    }
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        FirebaseApp.configure()
        Self.updateOrientation()

        Messaging.messaging().delegate = self
        
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(
            options: authOptions,
            completionHandler: { _, _ in }
        )
        
        application.registerForRemoteNotifications()

        AppsFlyerLib.shared().appleAppID = "6757468825"
        AppsFlyerLib.shared().appsFlyerDevKey = "rXinEzkAwku6H9mDGCx7JY"
        AppsFlyerLib.shared().delegate = self
        AppsFlyerLib.shared().isDebug = false
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(didBecomeActiveNotification),
                                               name: UIApplication.didBecomeActiveNotification,
                                               object: nil)
        
        return true
    }
    
    @objc func didBecomeActiveNotification() {
        AppsFlyerLib.shared().start()
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
        
        Task { @MainActor in
            await JinjoyDataLibrary.shared.handleJinjoytrackPushOpen(
                handleJinjoyadditionalHeaders: nil
            )
        }
    }
    
    // MARK: - Remote Notifications
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        #if DEBUG
        Messaging.messaging().apnsToken = deviceToken
        Messaging.messaging().setAPNSToken(deviceToken, type: .sandbox)
        #else
        Messaging.messaging().apnsToken = deviceToken
        Messaging.messaging().setAPNSToken(deviceToken, type: .prod)
        #endif
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
    }
}

// MARK: - MessagingDelegate

extension AppDelegate: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        if let token = fcmToken {
            UserDefaults.standard.set(token, forKey: "FCMToken")
            UserDefaults.standard.synchronize()
            
            Task { @MainActor in
                await JinjoyDataLibrary.shared.handleJinjoyregisterFCMToken(
                    token,
                    handleJinjoyadditionalHeaders: nil
                )
            }
        }
    }
}

extension AppDelegate: AppsFlyerLibDelegate {
    func onConversionDataSuccess(_ data: [AnyHashable: Any]) {
        guard !UserDefaults.standard.bool(forKey: "isLauchedBefore") else { return }
        
        var appsFlyerDataWithUID: [AnyHashable: Any] = data
        appsFlyerDataWithUID["apf_uid"] = AppsFlyerLib.shared().getAppsFlyerUID()
        
        var conversionDataDict: [String: Any] = [:]
        for (key, value) in appsFlyerDataWithUID {
            if let stringKey = key as? String {
                conversionDataDict[stringKey] = value
            }
        }
        if let jsonData = try? JSONSerialization.data(withJSONObject: conversionDataDict),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            UserDefaults.standard.set(jsonString, forKey: "AppsFlyerConversionDataJSON")
        }
        
        var additionalBodyData: [AnyHashable: Any] = [:]
        additionalBodyData["appsFlyerConversionData"] = appsFlyerDataWithUID
        
        Task { @MainActor in
            let response = await JinjoyDataLibrary.shared.handleJinjoyupdateStatus(
                handleJinjoyadditionalHeaders: nil,
                handleJinjoyadditionalBodyData: additionalBodyData
            ) {
                DispatchQueue.main.async {
                    AppDelegate.applicationOrientation = .allButUpsideDown
                    UIViewController.attemptRotationToDeviceOrientation()
                }
            }
            
            if let response = response,
               let encoded = try? JSONEncoder().encode(response),
               let jsonString = String(data: encoded, encoding: .utf8) {
                UserDefaults.standard.set(jsonString, forKey: "LastLibraryResponse")
            }
        }
        
        UserDefaults.standard.set(true, forKey: "isLauchedBefore")
    }

    func onConversionDataFail(_ error: Error) {
        var appsFlyerDataWithUID: [AnyHashable: Any] = [:]
        appsFlyerDataWithUID["apf_uid"] = AppsFlyerLib.shared().getAppsFlyerUID()
        
        var additionalBodyData: [AnyHashable: Any] = [:]
        additionalBodyData["appsFlyerConversionData"] = appsFlyerDataWithUID
        
        Task { @MainActor in
            let _ = await JinjoyDataLibrary.shared.handleJinjoyupdateStatus(
                handleJinjoyadditionalHeaders: nil,
                handleJinjoyadditionalBodyData: additionalBodyData
            ) {
                DispatchQueue.main.async {
                    AppDelegate.applicationOrientation = .allButUpsideDown
                    UIViewController.attemptRotationToDeviceOrientation()
                }
            }
        }
        UserDefaults.standard.set(true, forKey: "isLauchedBefore")
    }
}
