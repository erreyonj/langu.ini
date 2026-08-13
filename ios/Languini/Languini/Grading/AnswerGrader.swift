import Foundation

struct GradeResult: Sendable, Equatable {
    enum Outcome: String, Sendable {
        case perfect
        case partial
        case fail
        case tabooHit
        case ungraded
    }

    var outcome: Outcome
    var score: Double // 0...1
    var matchedRequired: [String]
    var missingRequired: [String]
    var hitForbidden: [String]
    var feedback: String

    static let ungraded = GradeResult(
        outcome: .ungraded,
        score: 0,
        matchedRequired: [],
        missingRequired: [],
        hitForbidden: [],
        feedback: "LLM grading not wired yet"
    )
}

struct RecipeRequirements: Sendable, Equatable {
    var difficulty: Int
    var requiredTokens: [String]
    var forbiddenTokens: [String]
    var ingredients: [Ingredient]
    var displayPrompt: String

    struct Ingredient: Sendable, Equatable, Identifiable {
        var id: String { "\(kind)-\(label)" }
        var kind: String
        var label: String
        var token: String
    }
}

enum GradingExpectation: Sendable, Equatable {
    case tokens(required: [String], forbidden: [String], fuzzy: Bool)
    case sentenceRecipe(RecipeRequirements)
    // future: case semantic(prompt: String, rubric: String)
}

protocol AnswerGrader: Sendable {
    func grade(response: String, expectation: GradingExpectation) async -> GradeResult
}
