import SwiftUI
import Combine

@MainActor
final class CatchphraseViewModel: ObservableObject {
    @Published var deck: [CatchphraseCard] = []
    @Published var index = 0
    @Published var response = ""
    @Published var lastResult: GradeResult?
    @Published var scoreTotal: Double = 0
    @Published var secondsRemaining = 45
    @Published var isRunning = false
    @Published var difficulty = 1.0

    private var timer: Timer?
    private weak var app: AppModel?

    func bind(app: AppModel) {
        self.app = app
    }

    var current: CatchphraseCard? {
        guard deck.indices.contains(index) else { return nil }
        return deck[index]
    }

    func start() {
        guard let app else { return }
        let maxDiff = Int(difficulty.rounded())
        deck = app.container.contentRepository.catchphraseCards
            .filter { $0.difficulty <= maxDiff }
            .shuffled()
        if deck.isEmpty {
            deck = app.container.contentRepository.catchphraseCards.shuffled()
        }
        index = 0
        scoreTotal = 0
        lastResult = nil
        response = ""
        secondsRemaining = 45
        isRunning = true
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }

    func tick() {
        guard isRunning, let app else { return }
        if secondsRemaining <= 1 {
            secondsRemaining = 0
            stop()
            Task {
                await app.container.contentRepository.recordSession(
                    mode: .catchphrase,
                    score: scoreTotal,
                    detail: ["cards": "\(index)"]
                )
            }
            return
        }
        secondsRemaining -= 1
    }

    func submit() async {
        guard let app, let card = current else { return }
        let grade = await app.container.grader.grade(
            response: response,
            expectation: .tokens(
                required: card.answerTokens,
                forbidden: card.tabooTokens,
                fuzzy: true
            )
        )
        lastResult = grade
        scoreTotal += grade.score
        response = ""
        if grade.outcome == .perfect || grade.outcome == .partial {
            advance()
        }
    }

    func skip() {
        lastResult = nil
        response = ""
        advance()
    }

    private func advance() {
        if index + 1 < deck.count {
            index += 1
        } else {
            stop()
        }
    }

    deinit {
        timer?.invalidate()
    }
}

struct CatchphraseView: View {
    @EnvironmentObject private var app: AppModel
    @StateObject private var speech = SpeechInputController()
    @StateObject private var vm = CatchphraseViewModel()

    var body: some View {
        DeviceFrame {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("langu.ini")
                        .font(LNTheme.Fonts.headline)
                    Spacer()
                    Text("catchphrase")
                        .font(LNTheme.Fonts.caption)
                        .foregroundStyle(LNTheme.Colors.ink.opacity(0.55))
                }

                LEDScreen(height: 128) {
                    if let card = vm.current, vm.isRunning {
                        MarqueeText(text: card.promptText)
                    } else if !vm.isRunning && vm.secondsRemaining == 0 {
                        Text("TIME · score \(String(format: "%.1f", vm.scoreTotal))")
                            .font(LNTheme.Fonts.led)
                    } else {
                        Text("CATCHPHRASE / TABOO")
                            .font(LNTheme.Fonts.led)
                    }
                }

                HStack {
                    KnobControl(label: "DIFF", value: $vm.difficulty, range: 0...2)
                    Spacer()
                    Text("\(vm.secondsRemaining)s")
                        .font(LNTheme.Fonts.headline)
                        .foregroundStyle(LNTheme.Colors.ink)
                    Spacer()
                    Text(String(format: "%.1f pts", vm.scoreTotal))
                        .font(LNTheme.Fonts.body)
                }

                if let result = vm.lastResult {
                    Text(result.feedback)
                        .font(LNTheme.Fonts.caption)
                        .foregroundStyle(result.outcome == .tabooHit ? LNTheme.Colors.salmon : LNTheme.Colors.royal)
                }

                ResponseBar(
                    text: $vm.response,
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
                    MPCPad(title: "START", color: LNTheme.Colors.sky) { vm.start() }
                    MPCPad(title: "SKIP", color: LNTheme.Colors.padDark) { vm.skip() }
                    MPCPad(title: "STOP", color: LNTheme.Colors.salmon) { vm.stop() }
                    MPCPad(title: "HOME", color: LNTheme.Colors.blush, textColor: LNTheme.Colors.ink) {
                        vm.stop()
                        app.goHome()
                    }
                }
            }
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.75, green: 0.88, blue: 0.95),
                    LNTheme.Colors.atmosphere,
                    Color(red: 0.95, green: 0.84, blue: 0.80)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
        .onAppear {
            vm.bind(app: app)
            Task { await speech.prepare() }
        }
        .onDisappear {
            vm.stop()
            speech.stop()
        }
    }
}
