import Foundation
import Combine

@MainActor
final class ContentRepository: ObservableObject {
    @Published private(set) var vocab: [VocabItem] = []
    @Published private(set) var verbs: [VerbItem] = []
    @Published private(set) var conjugations: [VerbConjugation] = []
    @Published private(set) var catchphraseCards: [CatchphraseCard] = []
    @Published private(set) var customWords: [UserCustomWord] = []
    @Published private(set) var srsCards: [SRSCard] = []
    @Published private(set) var usingRemote = false
    @Published private(set) var statusMessage = "seed"

    private let supabase: SupabaseClientProvider
    private let deviceID: String
    private let localSRSKey = "languini.srs_cards"
    private let localCustomKey = "languini.custom_words"

    init(supabase: SupabaseClientProvider, deviceID: String) {
        self.supabase = supabase
        self.deviceID = deviceID
    }

    func load() async {
        loadLocalOverrides()
        loadSeed()

        guard SupabaseConfig.isConfigured else {
            statusMessage = "offline seed"
            usingRemote = false
            return
        }

        do {
            async let remoteVocab: [VocabItem] = supabase.fetch("vocab_items", queryItems: [
                URLQueryItem(name: "select", value: "*")
            ])
            async let remoteVerbs: [VerbItem] = supabase.fetch("verbs", queryItems: [
                URLQueryItem(name: "select", value: "*")
            ])
            async let remoteConj: [VerbConjugation] = supabase.fetch("verb_conjugations", queryItems: [
                URLQueryItem(name: "select", value: "*")
            ])
            async let remoteCards: [CatchphraseCard] = supabase.fetch("catchphrase_cards", queryItems: [
                URLQueryItem(name: "select", value: "*")
            ])
            async let remoteCustom: [UserCustomWord] = supabase.fetch("user_custom_words", queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "device_id", value: "eq.\(deviceID)")
            ])
            async let remoteSRS: [SRSCard] = supabase.fetch("srs_cards", queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "device_id", value: "eq.\(deviceID)")
            ])

            let (v, vb, c, cards, custom, srs) = try await (remoteVocab, remoteVerbs, remoteConj, remoteCards, remoteCustom, remoteSRS)
            if !v.isEmpty { vocab = v }
            if !vb.isEmpty { verbs = vb }
            if !c.isEmpty { conjugations = c }
            if !cards.isEmpty { catchphraseCards = cards }
            if !custom.isEmpty {
                customWords = custom
                persistCustomLocal()
            }
            if !srs.isEmpty {
                srsCards = srs
                persistSRSLocal()
            }
            usingRemote = true
            statusMessage = "supabase"
        } catch {
            usingRemote = false
            statusMessage = "seed (remote failed)"
        }
    }

    func glossaryEntries(search: String = "") -> [GlossaryEntry] {
        var entries: [GlossaryEntry] = []
        entries += vocab.map {
            GlossaryEntry(id: $0.id, term: $0.word, definition: $0.glossEn, kind: .vocab, difficulty: $0.difficulty, tags: $0.tags)
        }
        entries += verbs.map {
            GlossaryEntry(id: $0.id, term: $0.infinitive, definition: $0.glossEn, kind: .verb, difficulty: 1, tags: ["verb"])
        }
        entries += customWords.map {
            GlossaryEntry(id: $0.id, term: $0.word, definition: $0.glossEn, kind: .custom, difficulty: $0.difficulty, tags: $0.tags)
        }
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else {
            return entries.sorted { $0.term.localizedCaseInsensitiveCompare($1.term) == .orderedAscending }
        }
        return entries
            .filter {
                $0.term.lowercased().contains(q) || $0.definition.lowercased().contains(q)
            }
            .sorted { $0.term.localizedCaseInsensitiveCompare($1.term) == .orderedAscending }
    }

    func addWord(word: String, glossEn: String, pos: String, difficulty: Int, tags: [String]) async throws {
        let item = UserCustomWord(
            id: UUID(),
            deviceId: deviceID,
            word: word.trimmingCharacters(in: .whitespacesAndNewlines),
            glossEn: glossEn.trimmingCharacters(in: .whitespacesAndNewlines),
            pos: pos,
            tags: tags,
            difficulty: difficulty
        )
        customWords.append(item)
        persistCustomLocal()

        if SupabaseConfig.isConfigured {
            let _: [UserCustomWord] = try await supabase.insert("user_custom_words", body: [item])
        }
    }

    func upsertSRS(_ card: SRSCard) async {
        if let idx = srsCards.firstIndex(where: { $0.itemKind == card.itemKind && $0.itemId == card.itemId }) {
            srsCards[idx] = card
        } else {
            srsCards.append(card)
        }
        persistSRSLocal()
        if SupabaseConfig.isConfigured {
            try? await supabase.upsert(
                "srs_cards",
                body: [card],
                onConflict: "device_id,item_kind,item_id"
            )
        }
    }

    func srsCard(forKind kind: String, itemId: UUID) -> SRSCard? {
        srsCards.first { $0.itemKind == kind && $0.itemId == itemId }
    }

    func recordSession(mode: GameMode, score: Double, detail: [String: String]) async {
        let row = SessionScore(
            id: UUID(),
            deviceId: deviceID,
            mode: mode.rawValue,
            score: score,
            detail: detail,
            createdAt: Date()
        )
        if SupabaseConfig.isConfigured {
            let _: [SessionScore] = (try? await supabase.insert("session_scores", body: [row])) ?? []
        }
    }

    private func loadSeed() {
        vocab = SeedLoader.load("vocab", as: [VocabItem].self) ?? []
        verbs = SeedLoader.load("verbs", as: [VerbItem].self) ?? []
        conjugations = SeedLoader.load("verb_conjugations", as: [VerbConjugation].self) ?? []
        catchphraseCards = SeedLoader.load("catchphrase_prompts", as: [CatchphraseCard].self) ?? []
    }

    private func loadLocalOverrides() {
        if let data = UserDefaults.standard.data(forKey: localCustomKey),
           let decoded = try? JSONDecoder().decode([UserCustomWord].self, from: data) {
            customWords = decoded
        }
        if let data = UserDefaults.standard.data(forKey: localSRSKey),
           let decoded = try? JSONDecoder().decode([SRSCard].self, from: data) {
            srsCards = decoded
        }
    }

    private func persistCustomLocal() {
        if let data = try? JSONEncoder().encode(customWords) {
            UserDefaults.standard.set(data, forKey: localCustomKey)
        }
    }

    private func persistSRSLocal() {
        if let data = try? JSONEncoder().encode(srsCards) {
            UserDefaults.standard.set(data, forKey: localSRSKey)
        }
    }
}

enum SeedLoader {
    static func load<T: Decodable>(_ name: String, as type: T.Type) -> T? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json", subdirectory: "Seed")
                ?? Bundle.main.url(forResource: name, withExtension: "json") else {
            return nil
        }
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}
