import Foundation

enum DeviceIdentity {
    static let shared = DeviceIdentityStore()
}

final class DeviceIdentityStore {
    private let key = "languini.device_id"

    var id: String {
        if let existing = UserDefaults.standard.string(forKey: key) {
            return existing
        }
        let fresh = UUID().uuidString
        UserDefaults.standard.set(fresh, forKey: key)
        return fresh
    }
}
