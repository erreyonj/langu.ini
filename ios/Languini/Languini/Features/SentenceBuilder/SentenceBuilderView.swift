import SwiftUI
import Combine

@MainActor
final class SentenceBuilderViewModel: ObservableObject {
    @Published var difficulty = 1.0
    @Published var recipe: RecipeRequirements?
    @Published var response = ""
    @Published var lastResult: GradeResult?
    @Published var streak = 0
    @Published var sessionScore: Double = 0

    private weak var app: AppModel?

    func bind(app: AppModel) {
        self.app = app
        if recipe == nil {
            deal()
        }
    }

    func deal() {
        guard let app else { return }
        let repo = app.container.contentRepository
        recipe = RecipeGenerator.make(
            difficulty: Int(difficulty.rounded()),
            vocab: repo.vocab + repo.customWords.map {
                VocabItem(
                    id: $0.id,
                    word: $0.word,
                    glossEn: $0.glossEn,
                    pos: $0.pos,
                    tags: $0.tags,
                    difficulty: $0.difficulty,
                    example: nil
                )
            },
            verbs: repo.verbs,
            conjugations: repo.conjugations
        )
        response = ""
        lastResult = nil
    }

    func submit() async {
        guard let app, let recipe else { return }
        let grade = await app.container.grader.grade(
            response: response,
            expectation: .sentenceRecipe(recipe)
        )
        lastResult = grade
        sessionScore += grade.score

        if grade.outcome == .perfect {
            streak += 1
        } else if grade.outcome == .fail || grade.outcome == .tabooHit {
            streak = 0
        }

        // SRS update against first vocab ingredient when present
        if let vocabIngredient = recipe.ingredients.first(where: { $0.kind == "vocab" }),
           let vocabItem = app.container.contentRepository.vocab.first(where: { $0.word.caseInsensitiveCompare(vocabIngredient.token) == .orderedSame })
            ?? app.container.contentRepository.customWords.first(where: { $0.word.caseInsensitiveCompare(vocabIngredient.token) == .orderedSame }).map({
                VocabItem(id: $0.id, word: $0.word, glossEn: $0.glossEn, pos: $0.pos, tags: $0.tags, difficulty: $0.difficulty, example: nil)
            }) {
            let existing = app.container.contentRepository.srsCard(forKind: "vocab", itemId: vocabItem.id)
                ?? app.container.srsScheduler.newCard(
                    deviceId: app.container.deviceID,
                    itemKind: "vocab",
                    itemId: vocabItem.id
                )
            let rating = SRSRating.from(score: grade.score)
            let updated = app.container.srsScheduler.apply(rating: rating, to: existing)
            await app.container.contentRepository.upsertSRS(updated)
        }

        await app.container.contentRepository.recordSession(
            mode: .sentenceBuilder,
            score: grade.score,
            detail: [
                "difficulty": "\(recipe.difficulty)",
                "outcome": grade.outcome.rawValue
            ]
        )
    }
}

struct SentenceBuilderView: View {
    @EnvironmentObject private var app: AppModel
    @StateObject private var speech = SpeechInputController()
    @StateObject private var vm = SentenceBuilderViewModel()

    var body: some View {
        DeviceFrame {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("langu.ini")
                        .font(LNTheme.Fonts.headline)
                    Spacer()
                    Text("sentence builder")
                        .font(LNTheme.Fonts.caption)
                        .foregroundStyle(LNTheme.Colors.ink.opacity(0.55))
                }

                LEDScreen(height: 150) {
                    ScrollView {
                        Text(vm.recipe?.displayPrompt ?? "Deal a recipe…")
                            .font(LNTheme.Fonts.led)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                HStack {
                    KnobControl(label: "LVL", value: $vm.difficulty, range: 0...3)
                        .onChange(of: vm.difficulty) { _, _ in vm.deal() }
                    Spacer()
                    Text("streak \(vm.streak)")
                        .font(LNTheme.Fonts.body)
                    Text(String(format: "%.1f", vm.sessionScore))
                        .font(LNTheme.Fonts.headline)
                }

                if let ingredients = vm.recipe?.ingredients {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: LNTheme.Spacing.gridGap), count: 4),
                        spacing: LNTheme.Spacing.gridGap
                    ) {
                        ForEach(Array(ingredients.enumerated()), id: \.element.id) { idx, item in
                            MPCPad(
                                title: item.label.uppercased(),
                                color: padColor(idx),
                                textColor: idx == 3 ? LNTheme.Colors.ink : .white
                            ) {}
                        }
                    }
                }

                if let result = vm.lastResult {
                    Text("\(result.outcome.rawValue) · \(result.feedback)")
                        .font(LNTheme.Fonts.caption)
                        .foregroundStyle(LNTheme.Colors.royal)
                }

                ResponseBar(
                    text: $vm.response,
                    placeholder: "construct your sentence…",
                    isListening: speech.isListening,
                    onMicTap: { speech.toggle() },
                    onSubmit: { Task { await vm.submit() } }
                )
                .onChange(of: speech.transcript) { _, newValue in
                    if speech.isListening { vm.response = newValue }
                }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: LNTheme.Spacing.gridGap), count: 4),
                    spacing: LNTheme.Spacing.gridGap
                ) {
                    MPCPad(title: "DEAL", color: LNTheme.Colors.sky) { vm.deal() }
                    MPCPad(title: "CHECK", color: LNTheme.Colors.royal) {
                        Task { await vm.submit() }
                    }
                    MPCPad(title: "CLEAR", color: LNTheme.Colors.padDark) { vm.response = "" }
                    MPCPad(title: "HOME", color: LNTheme.Colors.blush, textColor: LNTheme.Colors.ink) {
                        app.goHome()
                    }
                }
            }
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.93, green: 0.86, blue: 0.80),
                    LNTheme.Colors.atmosphere,
                    Color(red: 0.78, green: 0.86, blue: 0.94)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .onAppear {
            vm.bind(app: app)
            Task { await speech.prepare() }
        }
        .onDisappear { speech.stop() }
    }

    private func padColor(_ idx: Int) -> Color {
        switch idx % 4 {
        case 0: return LNTheme.Colors.padDark
        case 1: return LNTheme.Colors.sky
        case 2: return LNTheme.Colors.salmon
        default: return LNTheme.Colors.blush
        }
    }
}
