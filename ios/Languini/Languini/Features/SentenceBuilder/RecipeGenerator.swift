import Foundation

enum RecipeGenerator {
    static func make(
        difficulty: Int,
        vocab: [VocabItem],
        verbs: [VerbItem],
        conjugations: [VerbConjugation]
    ) -> RecipeRequirements {
        let level = max(0, difficulty)
        let wordPool = vocab.filter { $0.difficulty <= level }.nilIfEmpty ?? vocab
        let vocabPick = wordPool.randomElement() ?? VocabItem(
            id: UUID(),
            word: "agua",
            glossEn: "water",
            pos: "noun",
            tags: ["drink"],
            difficulty: 0,
            example: nil
        )

        if level == 0 {
            return RecipeRequirements(
                difficulty: 0,
                requiredTokens: [vocabPick.word],
                forbiddenTokens: [],
                ingredients: [
                    .init(kind: "vocab", label: vocabPick.word, token: vocabPick.word)
                ],
                displayPrompt: "Say or write: \(vocabPick.word)"
            )
        }

        let verbPick = verbs.randomElement() ?? VerbItem(
            id: UUID(),
            infinitive: "querer",
            glossEn: "to want",
            irregular: true
        )
        let tense = level >= 2 ? (["present", "preterite"].randomElement() ?? "present") : "present"
        let person = "yo"
        let conj = conjugations.first {
            $0.verbId == verbPick.id && $0.tense == tense && $0.person == person
        }
        let form = conj?.form ?? defaultConjugation(infinitive: verbPick.infinitive, person: person)

        var required = ["yo", form, vocabPick.word]
        var ingredients: [RecipeRequirements.Ingredient] = [
            .init(kind: "subject", label: "yo", token: "yo"),
            .init(kind: "verb", label: "\(verbPick.infinitive) (\(tense))", token: form),
            .init(kind: "vocab", label: vocabPick.word, token: vocabPick.word)
        ]

        if level >= 1 {
            required.append("por favor")
            ingredients.append(.init(kind: "polite", label: "por favor", token: "por favor"))
        }

        if level >= 2 {
            // Extra crumb — negation scaffolding for later levels
            // Keep optional for rule grader: require "no" only at L2+
            required.append("no")
            ingredients.append(.init(kind: "negation", label: "no", token: "no"))
        }

        let exampleHint: String
        if level >= 2 {
            exampleHint = "No \(form) \(vocabPick.word), por favor"
        } else {
            exampleHint = "Yo \(form) \(vocabPick.word), por favor"
        }

        return RecipeRequirements(
            difficulty: level,
            requiredTokens: required,
            forbiddenTokens: [],
            ingredients: ingredients,
            displayPrompt: "Build a sentence. Ingredients: \(ingredients.map(\.label).joined(separator: " · "))\nTarget shape ≈ \(exampleHint)"
        )
    }

    private static func defaultConjugation(infinitive: String, person: String) -> String {
        // Tiny fallback for missing conjugation rows
        if infinitive == "querer" { return "quiero" }
        if infinitive == "tener" { return "tengo" }
        if infinitive == "beber" { return "bebo" }
        if infinitive.hasSuffix("ar") {
            let stem = String(infinitive.dropLast(2))
            return person == "yo" ? stem + "o" : stem + "a"
        }
        if infinitive.hasSuffix("er") || infinitive.hasSuffix("ir") {
            let stem = String(infinitive.dropLast(2))
            return person == "yo" ? stem + "o" : stem + "e"
        }
        return infinitive
    }
}

private extension Array {
    var nilIfEmpty: Self? { isEmpty ? nil : self }
}
