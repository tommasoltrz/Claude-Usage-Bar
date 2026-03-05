import Foundation

enum KeychainService {
    private static let tokenKey = "savedAccessToken"

    static func getAccessToken() -> String? {
        if let saved = UserDefaults.standard.string(forKey: tokenKey), !saved.isEmpty {
            return saved
        }
        return nil
    }

    static func saveAccessToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: tokenKey)
    }

    static func clearAccessToken() {
        UserDefaults.standard.removeObject(forKey: tokenKey)
    }

    static var hasToken: Bool {
        guard let token = UserDefaults.standard.string(forKey: tokenKey) else { return false }
        return !token.isEmpty
    }
}
