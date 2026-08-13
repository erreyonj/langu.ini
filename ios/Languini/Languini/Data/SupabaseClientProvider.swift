import Foundation

/// Minimal PostgREST client for the prototype.
/// Uses the publishable/anon key only — never the service-role/secret key.
actor SupabaseClientProvider {
    struct RemoteError: Error, LocalizedError {
        var message: String
        var errorDescription: String? { message }
    }

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(session: URLSession = .shared) {
        self.session = session
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
    }

    func fetch<T: Decodable>(_ table: String, queryItems: [URLQueryItem] = []) async throws -> T {
        guard let base = SupabaseConfig.url, let key = SupabaseConfig.anonKey else {
            throw RemoteError(message: "Supabase not configured")
        }
        var components = URLComponents(url: base.appendingPathComponent("rest/v1/\(table)"), resolvingAgainstBaseURL: false)!
        components.queryItems = queryItems.isEmpty ? nil : queryItems
        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"
        request.setValue(key, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        try validate(response: response, data: data)
        return try decoder.decode(T.self, from: data)
    }

    func insert<T: Encodable, R: Decodable>(_ table: String, body: T) async throws -> R {
        guard let base = SupabaseConfig.url, let key = SupabaseConfig.anonKey else {
            throw RemoteError(message: "Supabase not configured")
        }
        var request = URLRequest(url: base.appendingPathComponent("rest/v1/\(table)"))
        request.httpMethod = "POST"
        request.setValue(key, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("return=representation", forHTTPHeaderField: "Prefer")
        request.httpBody = try encoder.encode(body)

        let (data, response) = try await session.data(for: request)
        try validate(response: response, data: data)
        return try decoder.decode(R.self, from: data)
    }

    func upsert<T: Encodable>(_ table: String, body: T, onConflict: String) async throws {
        guard let base = SupabaseConfig.url, let key = SupabaseConfig.anonKey else {
            throw RemoteError(message: "Supabase not configured")
        }
        var components = URLComponents(url: base.appendingPathComponent("rest/v1/\(table)"), resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "on_conflict", value: onConflict)]
        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue(key, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("resolution=merge-duplicates,return=minimal", forHTTPHeaderField: "Prefer")
        request.httpBody = try encoder.encode(body)

        let (data, response) = try await session.data(for: request)
        try validate(response: response, data: data)
    }

    private func validate(response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else {
            throw RemoteError(message: "Invalid response")
        }
        guard (200..<300).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw RemoteError(message: "HTTP \(http.statusCode): \(body)")
        }
    }
}
