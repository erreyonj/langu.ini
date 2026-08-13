import Foundation

struct VocabItem: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var word: String
    var glossEn: String
    var pos: String
    var tags: [String]
    var difficulty: Int
    var example: String?

    enum CodingKeys: String, CodingKey {
        case id, word, pos, tags, difficulty, example
        case glossEn = "gloss_en"
    }
}

struct VerbItem: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var infinitive: String
    var glossEn: String
    var irregular: Bool

    enum CodingKeys: String, CodingKey {
        case id, infinitive, irregular
        case glossEn = "gloss_en"
    }
}

struct VerbConjugation: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var verbId: UUID
    var tense: String
    var person: String
    var form: String

    enum CodingKeys: String, CodingKey {
        case id, tense, person, form
        case verbId = "verb_id"
    }
}

struct CatchphraseCard: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var promptText: String
    var answerTokens: [String]
    var tabooTokens: [String]
    var difficulty: Int

    enum CodingKeys: String, CodingKey {
        case id, difficulty
        case promptText = "prompt_text"
        case answerTokens = "answer_tokens"
        case tabooTokens = "taboo_tokens"
    }
}

struct UserCustomWord: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var deviceId: String
    var word: String
    var glossEn: String
    var pos: String
    var tags: [String]
    var difficulty: Int

    enum CodingKeys: String, CodingKey {
        case id, word, pos, tags, difficulty
        case deviceId = "device_id"
        case glossEn = "gloss_en"
    }
}

struct SRSCard: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var deviceId: String
    var itemKind: String
    var itemId: UUID
    var ease: Double
    var intervalDays: Double
    var dueAt: Date
    var reps: Int
    var lapses: Int

    enum CodingKeys: String, CodingKey {
        case id, ease, reps, lapses
        case deviceId = "device_id"
        case itemKind = "item_kind"
        case itemId = "item_id"
        case intervalDays = "interval_days"
        case dueAt = "due_at"
    }
}

struct SessionScore: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var deviceId: String
    var mode: String
    var score: Double
    var detail: [String: String]
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, mode, score, detail
        case deviceId = "device_id"
        case createdAt = "created_at"
    }
}

struct GlossaryEntry: Identifiable, Hashable, Sendable {
    var id: UUID
    var term: String
    var definition: String
    var kind: Kind
    var difficulty: Int
    var tags: [String]

    enum Kind: String, Hashable, Sendable {
        case vocab
        case verb
        case custom
    }
}

enum GameMode: String, Codable, Sendable {
    case catchphrase
    case sentenceBuilder = "sentence_builder"
    case glossary
}
