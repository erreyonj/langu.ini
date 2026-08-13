import Foundation

enum SupabaseConfig {
    /// Loaded from Info.plist keys set by Secrets.xcconfig.
    static var url: URL? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
              !raw.isEmpty,
              raw != "YOUR_SUPABASE_URL",
              let url = URL(string: raw) else {
            return nil
        }
        return url
    }

    static var anonKey: String? {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
              !key.isEmpty,
              key != "YOUR_SUPABASE_ANON_KEY" else {
            return nil
        }
        return key
    }

    static var isConfigured: Bool { url != nil && anonKey != nil }
}
