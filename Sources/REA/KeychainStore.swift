import Foundation
import Security
import REACore

struct KeychainStore {
    private let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "com.gilronald14.rea",
        kSecAttrAccount as String: "organizer-v1"
    ]

    func load() throws -> Organizer {
        var request = query
        request[kSecReturnData as String] = true
        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return Organizer() }
        try check(status)
        guard let data = result as? Data else { throw CocoaError(.fileReadCorruptFile) }
        return try JSONDecoder().decode(Organizer.self, from: data)
    }

    func save(_ organizer: Organizer) throws {
        let data = try JSONEncoder().encode(organizer)
        let changes = [kSecValueData as String: data]
        // Use the login keychain for local builds without a developer provisioning profile.
        let status = SecItemUpdate(query as CFDictionary, changes as CFDictionary)
        if status == errSecItemNotFound {
            var item = query
            item[kSecValueData as String] = data
            try check(SecItemAdd(item as CFDictionary, nil))
        } else {
            try check(status)
        }
    }

    private func check(_ status: OSStatus) throws {
        guard status == errSecSuccess else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }
}
