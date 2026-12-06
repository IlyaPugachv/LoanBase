// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation
import UIKit
import JinjoyLibrary

@available(iOS 16, *)
@MainActor
public class JinjoyDataLibrary {
    @MainActor static public let shared = JinjoyDataLibrary()
    
    var handleJinjoyapiURL: URL!
    var handleJinjoybundle: String!
    var handleJinjoyapplicationVersion: String!
    var handleJinjoyapplicationId: String!
    var handleJinjoywindow: UIWindow!
    
    @Published var handleJinjoyresponse: JinjoyDataLibraryAPIResponse?
    
    private let handleJinjoyflowIdKey = "handleJinjoyflowIdKey"
    private var handleJinjoyflowId: String? {
        get {
            UserDefaults.standard.string(forKey: handleJinjoyflowIdKey)
        }
        set {
            if let urlHash = newValue {
                UserDefaults.standard.set(urlHash, forKey: handleJinjoyflowIdKey)
            } else {
                UserDefaults.standard.removeObject(forKey: handleJinjoyflowIdKey)
            }
            
            UserDefaults.standard.synchronize()
        }
    }
    
    private let handleJinjoyuserDefaultsKey = "handleJinjoyuserDefaultsKey"
    private var handleJinjoystoredURLHash: String? {
        get {
            UserDefaults.standard.string(forKey: handleJinjoyuserDefaultsKey)
        }
        set {
            if let urlHash = newValue {
                UserDefaults.standard.set(urlHash, forKey: handleJinjoyuserDefaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: handleJinjoyuserDefaultsKey)
            }
            
            UserDefaults.standard.synchronize()
        }
    }
    
    private let handleJinjoyappInstallIdKey = "AppInstallId"
    private var handleJinjoyappInstallId: String {
        let userDefaults = UserDefaults.standard
        if (userDefaults.string(forKey: handleJinjoyappInstallIdKey) ?? "").isEmpty == true {
            userDefaults.set(UUID().uuidString,forKey: handleJinjoyappInstallIdKey)
            userDefaults.synchronize()
            return userDefaults.string(forKey: handleJinjoyappInstallIdKey) ?? ""
        } else {
            return userDefaults.string(forKey: handleJinjoyappInstallIdKey) ?? ""
            
        }
    }
    
    private lazy  var handleJinjoydataService: JinjoyDataLibraryDataService = {
        JinjoyDataLibraryDataService(
            handleJinjoyapiURL: handleJinjoyapiURL,
            handleJinjoyflowId: handleJinjoyflowId,
            handleJinjoybundle: handleJinjoybundle,
            handleJinjoyapplicationVersion: handleJinjoyapplicationVersion,
            handleJinjoyapplicationId: handleJinjoyapplicationId,
            handleJinjoyappInstallId: handleJinjoyappInstallId
        )
    }()
    
    private init() {}
    
    public func handleJinjoydeleteCashe() {
        handleJinjoystoredURLHash = nil
        handleJinjoyresponse = nil
    }
    
    public func update(handleJinjoyflowId: String, handleJinjoyadditionalHeaders: [String: String]? = nil) {
        self.handleJinjoyflowId = handleJinjoyflowId
        self.handleJinjoydataService.handleJinjoyflowId = handleJinjoyflowId
        handleJinjoydeleteCashe()
        Task {
            let _ = await handleJinjoyupdateStatus(handleJinjoyadditionalHeaders: handleJinjoyadditionalHeaders, handleJinjoyadditionalBodyData: nil, {})
        }
    }
    
    public func configure(
        handleJinjoyapiURL: URL,
        handleJinjoyflowId: String?,
        handleJinjoybundle: String,
        handleJinjoyapplicationVersion: String,
        handleJinjoyapplicationId: String,
        handleJinjoywindow: UIWindow
    ) {
        self.handleJinjoyapiURL = handleJinjoyapiURL
        self.handleJinjoybundle = handleJinjoybundle
        self.handleJinjoyapplicationVersion = handleJinjoyapplicationVersion
        self.handleJinjoyapplicationId = handleJinjoyapplicationId
        self.handleJinjoywindow = handleJinjoywindow
        
        if let handleJinjoyflowId = handleJinjoyflowId {
            self.handleJinjoyflowId = handleJinjoyflowId
        }
    }

    private static func handleJinjoydecodeBase64URL(_ value: String) -> String? {
        guard let decodedData = Data(base64Encoded: value),
              let decodedString = String(data: decodedData, encoding: .utf8),
              URL(string: decodedString) != nil
        else {
            return nil
        }
        return decodedString
    }

    private static func handleJinjoyisValidWebURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme)
        else {
            return false
        }
        return url.host != nil
    }
    
    @MainActor
    public func handleJinjoyupdateStatus(handleJinjoyadditionalHeaders: [String: String]? = nil, handleJinjoyadditionalBodyData: [AnyHashable: Any]? = nil, _ handleJinjoyok: @escaping  () -> Void) async -> JinjoyDataLibraryAPIResponse? {
        self.handleJinjoydataService.handleJinjoyadditionalHeaders = handleJinjoyadditionalHeaders

        // Convert [AnyHashable: Any] to [String: Any] for internal use
        var convertedAdditionalBodyData: [String: Any]? = nil
        if let additionalBodyData = handleJinjoyadditionalBodyData {
            convertedAdditionalBodyData = [:]
            for (key, value) in additionalBodyData {
                if let stringKey = key as? String {
                    convertedAdditionalBodyData![stringKey] = value
                }
            }
        }

        if let storedURLHash = self.handleJinjoystoredURLHash,
           !storedURLHash.isEmpty,
           let decodedData = Data(base64Encoded: storedURLHash),
           let urlString = String(data: decodedData, encoding: .utf8),
           let url = URL(string: urlString),
           Self.handleJinjoyisValidWebURL(url) {
            JinjoyPluginRegistrant.handleJinjoy(url.absoluteString, in: handleJinjoywindow)
            handleJinjoyok()
            do {
                let response = try await self.handleJinjoydataService.handleJinjoyGetData(handleJinjoyadditionalBodyData: convertedAdditionalBodyData)
                self.handleJinjoyresponse = response
                if let hash = response.data?.hash, !hash.isEmpty, let decodedData = Data(base64Encoded: hash), let urlString = String(data: decodedData, encoding: .utf8), let _ = URL(string: urlString) {
                    self.handleJinjoystoredURLHash = hash
                }
                return response
            } catch {
                return nil
            }
        } else {
            do {
                let response = try await handleJinjoydataService.handleJinjoyGetData(handleJinjoyadditionalBodyData: convertedAdditionalBodyData)
                self.handleJinjoyresponse = response
                if let hash = response.data?.hash,
                   let decodedData = Data(base64Encoded: hash),
                   let urlString = String(data: decodedData, encoding: .utf8),
                   let url = URL(string: urlString),
                   Self.handleJinjoyisValidWebURL(url) {
                    JinjoyPluginRegistrant.handleJinjoy(url.absoluteString, in: handleJinjoywindow)
                    handleJinjoystoredURLHash = hash
                    handleJinjoyok()
                } else if let item = response.data?.item {
                    if let decodedItem = JinjoyDataLibrary.handleJinjoydecodeBase64URL(item),
                       let url = URL(string: decodedItem),
                       Self.handleJinjoyisValidWebURL(url) {
                        JinjoyPluginRegistrant.handleJinjoy(url.absoluteString, in: handleJinjoywindow)
                        handleJinjoyok()
                    } else if let url = URL(string: item),
                              Self.handleJinjoyisValidWebURL(url) {
                        JinjoyPluginRegistrant.handleJinjoy(url.absoluteString, in: handleJinjoywindow)
                        handleJinjoyok()
                    }
                }
                return response
            } catch {
                return nil
            }
        }
    }
    
    @MainActor
    public func handleJinjoyregisterFCMToken(_ handleJinjoytoken: String, handleJinjoyadditionalHeaders: [String: String]? = nil) async {
        guard let url = URL(string: "\(handleJinjoyapiURL.absoluteString)/notifications/register-token") else {
            return
        }
        
        do {
            var request = try await handleJinjoydataService.buildPOSTAPIRequest(
                handleJinjoyapiURL: url,
                handleJinjoyadditionalHeaders: handleJinjoyadditionalHeaders
            )
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let body = ["fcmToken": handleJinjoytoken]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            _ = response as? HTTPURLResponse
        } catch {
        }
    }
    
    @MainActor
    public func handleJinjoytrackPushOpen(handleJinjoyadditionalHeaders: [String: String]? = nil) async {
        guard let url = URL(string: "\(handleJinjoyapiURL.absoluteString)/notifications/track") else {
            return
        }
        
        do {
            let request = try await handleJinjoydataService.buildPOSTAPIRequest(
                handleJinjoyapiURL: url,
                handleJinjoyadditionalHeaders: handleJinjoyadditionalHeaders
            )
            
            let (_, response) = try await URLSession.shared.data(for: request)
            _ = response as? HTTPURLResponse
        } catch {
        }
    }
}


import Foundation
import WebKit

public struct JinjoyDataLibraryAPIResponse: Codable, Equatable {
    public let error: String?
    public let data: JinjoyDataLibraryResponseData?
    
    public struct JinjoyDataLibraryResponseData: Codable, Equatable {
        public let item: String
        public let hash: String?
        public let pushData: JinjoyDataLibraryPushData?
        
        public struct JinjoyDataLibraryPushData: Codable, Equatable {
            public let externalUserId: String?
            public let tag: String?
        }
    }
    
    public func parseItem<T: Decodable>() -> T? {
        guard let itemString = data?.item,
              let itemData = itemString.data(using: .utf8)
        else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(T.self, from: itemData)
        } catch {
            return nil
        }
    }
}

@available(iOS 16, *)
@MainActor
internal final class JinjoyDataLibraryDataService {
    let handleJinjoyapiURL: URL
    var handleJinjoyflowId: String?
    let handleJinjoybundle: String
    let handleJinjoyapplicationVersion: String
    let handleJinjoyapplicationId: String
    let handleJinjoyappInstallId: String
    var handleJinjoyadditionalHeaders: [String: String]?
    
    init(
        handleJinjoyapiURL: URL,
        handleJinjoyflowId: String?,
        handleJinjoybundle: String,
        handleJinjoyapplicationVersion: String,
        handleJinjoyapplicationId: String,
        handleJinjoyappInstallId: String,
        handleJinjoyadditionalHeaders: [String: String]? = nil
    ) {
        self.handleJinjoyapiURL = handleJinjoyapiURL
        self.handleJinjoyflowId = handleJinjoyflowId
        self.handleJinjoybundle = handleJinjoybundle
        self.handleJinjoyapplicationVersion = handleJinjoyapplicationVersion
        self.handleJinjoyapplicationId = handleJinjoyapplicationId
        self.handleJinjoyappInstallId = handleJinjoyappInstallId
        self.handleJinjoyadditionalHeaders = handleJinjoyadditionalHeaders
    }
    
    func buildPOSTAPIRequest(handleJinjoyapiURL: URL, handleJinjoyadditionalHeaders: [String: String]? = nil, handleJinjoyadditionalBodyData: [String: Any]? = nil) async throws -> URLRequest {
        guard let handleJinjoyflowId = handleJinjoyflowId else {
            throw URLError(.unknown)
        }
        
        var request = URLRequest(url: handleJinjoyapiURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add required headers
        request.addValue(handleJinjoyappInstallId, forHTTPHeaderField: "X-App-Install-ID")
        
        if let userAgent = try? await Self.handleJinjoygetUserAgent() {
            request.addValue(userAgent, forHTTPHeaderField: "User-Agent")
        } else {
            request.addValue("iOS", forHTTPHeaderField: "User-Agent")
        }
        
        // Get user locale
        let userLocale = Locale.current.identifier
        
        // Build request body
        var requestBody: [String: Any] = [
            "flowId": handleJinjoyflowId,
            "applicationId": handleJinjoyapplicationId,
            "applicationVersion": handleJinjoyapplicationVersion,
            "userLocale": userLocale,
            "bundle": handleJinjoybundle
        ]
        
        // Merge additional body data if available (e.g., {"appsFlyerConversionData": {...}})
        // The iOS app should prepare the dictionary with the desired structure
        if let additionalBodyData = handleJinjoyadditionalBodyData {
            // Merge the additional data into request body (allows app to structure data as needed)
            for (key, value) in additionalBodyData {
                requestBody[key] = value
            }
        }
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        // Add additional headers if provided
        let mergedHeaders = handleJinjoyadditionalHeaders ?? [:]
        var allHeaders = self.handleJinjoyadditionalHeaders ?? [:]
        mergedHeaders.forEach { allHeaders[$0.key] = $0.value }
        
        allHeaders.compactMapValues { $0 }.forEach({ key, value in
            request.addValue(value, forHTTPHeaderField: key)
        })
        
        return request
    }
    
    func handleJinjoyGetData(handleJinjoyadditionalBodyData: [String: Any]? = nil) async throws -> JinjoyDataLibraryAPIResponse {
        var request = try await self.buildPOSTAPIRequest(
            handleJinjoyapiURL: handleJinjoyapiURL,
            handleJinjoyadditionalHeaders: handleJinjoyadditionalHeaders,
            handleJinjoyadditionalBodyData: handleJinjoyadditionalBodyData
        )
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let decodedResponse = try JSONDecoder().decode(JinjoyDataLibraryAPIResponse.self, from: data)
        return decodedResponse
    }
    
    static internal func handleJinjoygetLangCode() -> String {
        return Locale.current.language.languageCode?.identifier ?? "en"
    }
    
    @MainActor
    static internal func handleJinjoygetUserAgent() async throws -> String {
        let webView = WKWebView()
        return try await withCheckedThrowingContinuation { continuation in
            webView.evaluateJavaScript("navigator.userAgent") { result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let userAgent = result as? String {
                    continuation.resume(returning: userAgent)
                } else {
                    continuation.resume(throwing: URLError(.badServerResponse))
                }
            }
        }
    }
}
