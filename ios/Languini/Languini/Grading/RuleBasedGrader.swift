import Foundation

struct RuleBasedGrader: AnswerGrader {
    var stripAccents: Bool = true
    var maxFuzzyDistance: Int = 1

    func grade(response: String, expectation: GradingExpectation) async -> GradeResult {
        switch expectation {
        case let .tokens(required, forbidden, fuzzy):
            return gradeTokens(
                response: response,
                required: required,
                forbidden: forbidden,
                fuzzy: fuzzy
            )
        case let .sentenceRecipe(recipe):
            return gradeTokens(
                response: response,
                required: recipe.requiredTokens,
                forbidden: recipe.forbiddenTokens,
                fuzzy: true
            )
        }
    }

    private func gradeTokens(
        response: String,
        required: [String],
        forbidden: [String],
        fuzzy: Bool
    ) -> GradeResult {
        let responseTokens = tokenize(response)
        let normalizedRequired = required.map { normalize($0) }.filter { !$0.isEmpty }
        let normalizedForbidden = forbidden.map { normalize($0) }.filter { !$0.isEmpty }

        var matched: [String] = []
        var missing: [String] = []

        for req in normalizedRequired {
            if contains(token: req, in: responseTokens, fuzzy: fuzzy) {
                matched.append(req)
            } else {
                missing.append(req)
            }
        }

        let hitForbidden = normalizedForbidden.filter { forb in
            contains(token: forb, in: responseTokens, fuzzy: false)
        }

        if !hitForbidden.isEmpty {
            return GradeResult(
                outcome: .tabooHit,
                score: 0,
                matchedRequired: matched,
                missingRequired: missing,
                hitForbidden: hitForbidden,
                feedback: "Taboo word used: \(hitForbidden.joined(separator: ", "))"
            )
        }

        let score = normalizedRequired.isEmpty ? 0 : Double(matched.count) / Double(normalizedRequired.count)

        let outcome: GradeResult.Outcome
        if missing.isEmpty && !normalizedRequired.isEmpty {
            outcome = .perfect
        } else if matched.isEmpty {
            outcome = .fail
        } else {
            outcome = .partial
        }

        let feedback: String
        switch outcome {
        case .perfect:
            feedback = "All required pieces found"
        case .partial:
            feedback = "Missing: \(missing.joined(separator: ", "))"
        case .fail:
            feedback = "No required pieces matched"
        default:
            feedback = ""
        }

        return GradeResult(
            outcome: outcome,
            score: score,
            matchedRequired: matched,
            missingRequired: missing,
            hitForbidden: [],
            feedback: feedback
        )
    }

    private func tokenize(_ text: String) -> [String] {
        let folded = normalize(text)
        let separators = CharacterSet.alphanumerics.inverted
        return folded
            .components(separatedBy: separators)
            .map { String($0) }
            .filter { !$0.isEmpty }
    }

    private func normalize(_ text: String) -> String {
        var s = text.lowercased()
        if stripAccents {
            s = s.folding(options: .diacriticInsensitive, locale: Locale(identifier: "es_ES"))
        }
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func contains(token: String, in tokens: [String], fuzzy: Bool) -> Bool {
        if tokens.contains(token) { return true }
        if !fuzzy { return false }
        // Also allow multi-word required phrases joined without spaces against consecutive tokens
        if token.contains(" ") {
            let parts = token.split(separator: " ").map(String.init)
            if parts.count > 1 {
                for i in 0...(max(0, tokens.count - parts.count)) {
                    let slice = Array(tokens[i..<(i + parts.count)])
                    if zip(slice, parts).allSatisfy({ levenshtein($0, $1) <= maxFuzzyDistance }) {
                        return true
                    }
                }
            }
        }
        return tokens.contains { levenshtein($0, token) <= maxFuzzyDistance && min($0.count, token.count) <= 8 }
    }

    private func levenshtein(_ a: String, _ b: String) -> Int {
        let aChars = Array(a)
        let bChars = Array(b)
        if aChars.isEmpty { return bChars.count }
        if bChars.isEmpty { return aChars.count }

        var prev = Array(0...bChars.count)
        var cur = Array(repeating: 0, count: bChars.count + 1)

        for i in 1...aChars.count {
            cur[0] = i
            for j in 1...bChars.count {
                let cost = aChars[i - 1] == bChars[j - 1] ? 0 : 1
                cur[j] = min(
                    prev[j] + 1,
                    cur[j - 1] + 1,
                    prev[j - 1] + cost
                )
            }
            prev = cur
        }
        return prev[bChars.count]
    }
}
