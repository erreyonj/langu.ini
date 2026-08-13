import Foundation

/// Scaffold for future LLM grading via a Supabase Edge Function.
/// Do not call from production UI until an Edge Function + server-side secret are wired.
struct LLMAnswerGrader: AnswerGrader {
    /// Future: POST to Edge Function body shape.
    struct RequestBody: Codable, Sendable {
        var response: String
        var prompt: String
        var rubric: String
        var requiredTokens: [String]
        var forbiddenTokens: [String]
    }

    struct ResponseBody: Codable, Sendable {
        var score: Double
        var feedback: String
        var matched: [String]
        var missing: [String]
    }

    var endpointPath: String = "/functions/v1/grade-answer"
    var isEnabled: Bool = false

    func grade(response: String, expectation: GradingExpectation) async -> GradeResult {
        guard isEnabled else {
            return .ungraded
        }

        // Placeholder for future networking. Keep secret keys off-device.
        _ = response
        _ = expectation
        _ = RequestBody.self
        _ = ResponseBody.self
        _ = endpointPath

        assertionFailure("LLMAnswerGrader is not wired. Use RuleBasedGrader or enable an Edge Function.")
        return .ungraded
    }
}
