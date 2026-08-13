import SwiftUI

struct GlossaryView: View {
    @EnvironmentObject private var app: AppModel
    @State private var query = ""
    @State private var selected: GlossaryEntry?

    private var entries: [GlossaryEntry] {
        app.container.contentRepository.glossaryEntries(search: query)
    }

    var body: some View {
        DeviceFrame {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("langu.ini")
                        .font(LNTheme.Fonts.headline)
                    Spacer()
                    Text("glossary")
                        .font(LNTheme.Fonts.caption)
                        .foregroundStyle(LNTheme.Colors.ink.opacity(0.55))
                }

                LEDScreen(height: 120) {
                    if let selected {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(selected.term)
                                .font(LNTheme.Fonts.ledLarge)
                            Text(selected.definition)
                                .font(LNTheme.Fonts.led)
                                .opacity(0.9)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        MarqueeText(text: "scroll the bank · tap a term · add your own words")
                    }
                }

                TextField("search glossary…", text: $query)
                    .font(LNTheme.Fonts.body)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.85))
                    )

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(entries) { entry in
                            Button {
                                selected = entry
                            } label: {
                                HStack {
                                    Text(entry.term)
                                        .font(LNTheme.Fonts.body)
                                        .foregroundStyle(LNTheme.Colors.ink)
                                    Spacer()
                                    Text(entry.kind.rawValue)
                                        .font(LNTheme.Fonts.caption)
                                        .foregroundStyle(LNTheme.Colors.ink.opacity(0.45))
                                    Text("L\(entry.difficulty)")
                                        .font(LNTheme.Fonts.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(LNTheme.Colors.sky.opacity(0.35)))
                                }
                                .padding(.vertical, 6)
                            }
                            .buttonStyle(.plain)
                            Divider().opacity(0.25)
                        }
                    }
                }
                .frame(maxHeight: 260)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: LNTheme.Spacing.gridGap), count: 4),
                    spacing: LNTheme.Spacing.gridGap
                ) {
                    MPCPad(title: "ADD", color: LNTheme.Colors.salmon) {
                        app.open(.addWord)
                    }
                    MPCPad(title: "CLEAR", color: LNTheme.Colors.padDark) {
                        query = ""
                        selected = nil
                    }
                    MPCPad(title: "·", color: LNTheme.Colors.padDark) {}
                    MPCPad(title: "HOME", color: LNTheme.Colors.blush, textColor: LNTheme.Colors.ink) {
                        app.goHome()
                    }
                }
            }
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.80, green: 0.86, blue: 0.95),
                    LNTheme.Colors.atmosphere,
                    Color(red: 0.90, green: 0.88, blue: 0.84)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}
