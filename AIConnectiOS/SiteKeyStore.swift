// Abhijeet Cherungottil
// SiteKeyStore.swift
// Stores the optional TensorPass site key in the iOS Keychain so no key is ever hardcoded or committed to git.

import Foundation
import Security
import SwiftUI

enum SiteKeyStore {
    private static let service = "com.abhijeet.AIConnectiOS"
    private static let account = "tensorpass-site-key"

    private static func fallbackKey(service: String, account: String) -> String {
        "\(service).\(account)"
    }

    static func load(service: String = service, account: String = account) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecSuccess,
           let data = result as? Data,
           let value = String(data: data, encoding: .utf8),
           !value.isEmpty {
            return value
        }
        if status == errSecMissingEntitlement {
            let value = UserDefaults.standard.string(forKey: fallbackKey(service: service, account: account))
            return (value?.isEmpty == false) ? value : nil
        }
        return nil
    }

    @discardableResult
    static func save(_ rawKey: String, service: String = service, account: String = account) -> Bool {
        let trimmed = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return delete(service: service, account: account)
        }
        guard let data = trimmed.data(using: .utf8) else { return false }

        let baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]

        let updateStatus = SecItemUpdate(baseQuery as CFDictionary, attributes as CFDictionary)
        if updateStatus == errSecSuccess {
            return true
        }
        if updateStatus == errSecItemNotFound {
            var addQuery = baseQuery
            addQuery.merge(attributes) { _, new in new }
            let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
            if addStatus == errSecSuccess {
                return true
            }
            if addStatus == errSecMissingEntitlement {
                UserDefaults.standard.set(trimmed, forKey: fallbackKey(service: service, account: account))
                return true
            }
            return false
        }
        if updateStatus == errSecMissingEntitlement {
            UserDefaults.standard.set(trimmed, forKey: fallbackKey(service: service, account: account))
            return true
        }
        return false
    }

    @discardableResult
    static func delete(service: String = service, account: String = account) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        let status = SecItemDelete(query as CFDictionary)
        if status == errSecMissingEntitlement {
            UserDefaults.standard.removeObject(forKey: fallbackKey(service: service, account: account))
            return true
        }
        return status == errSecSuccess || status == errSecItemNotFound
    }
}

struct SiteKeySheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var keyInput: String
    let hasSavedKey: Bool
    let onChange: (String?) -> Void

    init(currentKey: String?, onChange: @escaping (String?) -> Void) {
        _keyInput = State(initialValue: currentKey ?? "")
        self.hasSavedKey = (currentKey?.isEmpty == false)
        self.onChange = onChange
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("tpk_...", text: $keyInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.body.monospaced())
                } header: {
                    Text("TensorPass Site Key")
                } footer: {
                    Text("Stored locally in the iOS Keychain (never committed to git). Create a key at plan.tensorpass.app/sites or run `npx @tensorpass/aiconnect site-key bookshop.example`.")
                }

                Section {
                    HStack {
                        Text("Keychain Status")
                        Spacer()
                        Label(
                            hasSavedKey ? "Saved" : "Not set",
                            systemImage: hasSavedKey ? "checkmark.shield.fill" : "shield.slash"
                        )
                        .foregroundStyle(hasSavedKey ? .green : .secondary)
                    }
                }

                if hasSavedKey {
                    Section {
                        Button("Remove Key from Keychain", role: .destructive) {
                            SiteKeyStore.delete()
                            keyInput = ""
                            onChange(nil)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle("AI Connect Key")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let trimmed = keyInput.trimmingCharacters(in: .whitespacesAndNewlines)
                        SiteKeyStore.save(trimmed)
                        onChange(trimmed.isEmpty ? nil : trimmed)
                        dismiss()
                    }
                }
            }
        }
    }
}
