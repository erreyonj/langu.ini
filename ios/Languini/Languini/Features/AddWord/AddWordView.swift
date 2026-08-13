import SwiftUI

struct AddWordView: View {
    @EnvironmentObject private var app: AppModel
    @State private var word = ""
    @State private var gloss = ""
    @State private var pos = "noun"
    @State private var difficulty = 1.0
    @State private var message: String?
    @State private var saving = false

    private let partsOfSpeech = ["noun", "verb", "adj", "phrase"]

    var body: some View {
        DeviceFrame {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("langu.ini")
                        .font(LNTheme.Fonts.headline)
                    Spacer()
                    Text("add word")
                        .font(LNTheme.Fonts.caption)
                        .foregroundStyle(LNTheme.Colors.ink.opacity(0.55))
                }

                LEDScreen(height: 110) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(word.isEmpty ? "NEW ENTRY" : word)
                            .font(LNTheme.Fonts.ledLarge)
                        Text(gloss.isEmpty ? "definition appears here" : gloss)
                            .font(LNTheme.Fonts.led)
                            .opacity(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                field("spanish word", text: $word)
                field("english gloss", text: $gloss)

                HStack {
                    ForEach(partsOfSpeech, id: \.self) { item in
                        MPCPad(
                            title: item.uppercased(),
                            color: pos == item ? LNTheme.Colors.sky : LNTheme.Colors.padDark
                        ) {
                            pos = item
                        }
                        .frame(height: 48)
                    }
                }

                HStack {
                    KnobControl(label: "DIFF", value: $difficulty, range: 0...3)
                    Spacer()
                    Text("level \(Int(difficulty.rounded()))")
                        .font(LNTheme.Fonts.body)
                }

                if let message {
                    Text(message)
                        .font(LNTheme.Fonts.caption)
                        .foregroundStyle(LNTheme.Colors.royal)
                }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: LNTheme.Spacing.gridGap), count: 4),
                    spacing: LNTheme.Spacing.gridGap
                ) {
                    MPCPad(title: "SAVE", color: LNTheme.Colors.salmon) {
                        Task { await save() }
                    }
                    MPCPad(title: "GLOSS", color: LNTheme.Colors.royal) {
                        app.open(.glossary)
                    }
                    MPCPad(title: "CLEAR", color: LNTheme.Colors.padDark) {
                        word = ""
                        gloss = ""
                        message = nil
                    }
                    MPCPad(title: "HOME", color: LNTheme.Colors.blush, textColor: LNTheme.Colors.ink) {
                        app.goHome()
                    }
                }
            }
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.86, blue: 0.82),
                    LNTheme.Colors.atmosphere,
                    Color(red: 0.82, green: 0.88, blue: 0.94)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .disabled(saving)
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .font(LNTheme.Fonts.body)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.85))
            )
    }

    private func save() async {
        let trimmedWord = word.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedGloss = gloss.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedWord.isEmpty, !trimmedGloss.isEmpty else {
            message = "Need both word and gloss"
            return
        }
        saving = true
        defer { saving = false }
        do {
            try await app.container.contentRepository.addWord(
                word: trimmedWord,
                glossEn: trimmedGloss,
                pos: pos,
                difficulty: Int(difficulty.rounded()),
                tags: ["custom"]
            )
            message = "Saved \(trimmedWord)"
            word = ""
            gloss = ""
        } catch {
            message = "Saved locally · remote: \(error.localizedDescription)"
        }
    }
}
