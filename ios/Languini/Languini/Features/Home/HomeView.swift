import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var app: AppModel

    var body: some View {
        DeviceFrame {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("langu.ini")
                            .font(LNTheme.Fonts.brand)
                            .foregroundStyle(LNTheme.Colors.ink)
                        Text("party deck · spanish lab")
                            .font(LNTheme.Fonts.caption)
                            .foregroundStyle(LNTheme.Colors.ink.opacity(0.55))
                    }
                    Spacer()
                    Text(app.container.contentRepository.statusMessage)
                        .font(LNTheme.Fonts.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(LNTheme.Colors.blush.opacity(0.7)))
                }

                LEDScreen(height: 132) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SELECT MODE")
                            .font(LNTheme.Fonts.caption)
                            .opacity(0.8)
                        Text("press a pad to load a bank")
                            .font(LNTheme.Fonts.led)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack(spacing: 18) {
                    KnobControl(label: "LVL", value: .constant(1))
                    KnobControl(label: "TEMPO", value: .constant(2))
                    KnobControl(label: "MIX", value: .constant(1.5))
                    Spacer()
                }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: LNTheme.Spacing.gridGap), count: 4),
                    spacing: LNTheme.Spacing.gridGap
                ) {
                    MPCPad(title: "CATCH\nPHRASE", color: LNTheme.Colors.sky) {
                        app.open(.catchphrase)
                    }
                    MPCPad(title: "SENTENCE\nBUILD", color: LNTheme.Colors.salmon) {
                        app.open(.sentenceBuilder)
                    }
                    MPCPad(title: "GLOSS\nARY", color: LNTheme.Colors.royal) {
                        app.open(.glossary)
                    }
                    MPCPad(title: "ADD\nWORD", color: LNTheme.Colors.blush, textColor: LNTheme.Colors.ink) {
                        app.open(.addWord)
                    }

                    ForEach(0..<8, id: \.self) { idx in
                        MPCPad(
                            title: idx == 0 ? "HOME" : "·",
                            color: LNTheme.Colors.padDark.opacity(idx == 0 ? 1 : 0.85)
                        ) {
                            if idx == 0 { app.goHome() }
                        }
                    }
                }
                .frame(minHeight: 220)

                Text("write · speak · score · repeat")
                    .font(LNTheme.Fonts.caption)
                    .foregroundStyle(LNTheme.Colors.ink.opacity(0.45))
                    .frame(maxWidth: .infinity)
            }
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.78, green: 0.86, blue: 0.93),
                    LNTheme.Colors.atmosphere,
                    Color(red: 0.93, green: 0.86, blue: 0.82)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}
