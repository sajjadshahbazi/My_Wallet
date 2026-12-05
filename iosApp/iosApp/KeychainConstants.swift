//
//  KeychainConstants.swift
//  
//
//  Created by Sajad Shahbazi on 11/2/26.
//


import Foundation
import Security
import Shared

private enum KeychainConstants {
    static let secretService = "org.sajad.shahabzi.mywallet.secrets"
    static let valueService = "org.sajad.shahabzi.mywallet.values"
    static let hasLaunchedFlag = "org.sajad.shahabzi.mywallet.hasLaunched"
}

/// Stores secrets and wallet metadata as device-only Keychain items.
/// Never logs values. Returns false/nil on failure.
final class KeychainStore: NSObject, SecretStoreBridge, KeyValueStoreBridge {

    override init() {
        super.init()
        wipeIfFreshInstall()
    }

    // MARK: SecretStoreBridge

    func putSecret(key: String, secret: String) -> Bool {
        save(service: KeychainConstants.secretService, key: key, value: secret)
    }

    func secretExists(key: String) -> Bool {
        SecItemCopyMatching(query(KeychainConstants.secretService, key) as CFDictionary, nil) == errSecSuccess
    }

    func getSecret(key: String) -> String? {
        read(service: KeychainConstants.secretService, key: key)
    }

    func removeSecret(key: String) -> Bool {
        delete(service: KeychainConstants.secretService, key: key)
    }

    // MARK: KeyValueStoreBridge

    func getValue(key: String) -> String? {
        read(service: KeychainConstants.valueService, key: key)
    }

    func putValue(key: String, value: String) -> Bool {
        save(service: KeychainConstants.valueService, key: key, value: value)
    }

    func removeValue(key: String) -> Bool {
        delete(service: KeychainConstants.valueService, key: key)
    }

    // MARK: Keychain helpers

    private func query(_ service: String, _ key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]
    }

    private func save(service: String, key: String, value: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }
        let base = query(service, key)
        SecItemDelete(base as CFDictionary)
        var attributes = base
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(attributes as CFDictionary, nil) == errSecSuccess
    }

    private func read(service: String, key: String) -> String? {
        var request = query(service, key)
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(request as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func delete(service: String, key: String) -> Bool {
        let status = SecItemDelete(query(service, key) as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }

    /// The Keychain survives uninstall: on the first launch after an install, remove our own items.
    private func wipeIfFreshInstall() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: KeychainConstants.hasLaunchedFlag) else { return }
        for service in [KeychainConstants.secretService, KeychainConstants.valueService] {
            let all: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
            ]
            SecItemDelete(all as CFDictionary)
        }
        defaults.set(true, forKey: KeychainConstants.hasLaunchedFlag)
    }
}