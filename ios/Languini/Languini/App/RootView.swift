import SwiftUI

struct RootView: View {
    @EnvironmentObject private var app: AppModel

    var body: some View {
        ZStack {
            LNTheme.Colors.atmosphere
                .ignoresSafeArea()

            switch app.route {
            case .boot:
                BootView()
                    .transition(.opacity)
            case .home:
                HomeView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            case .catchphrase:
                CatchphraseView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .sentenceBuilder:
                SentenceBuilderView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .glossary:
                GlossaryView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .addWord:
                AddWordView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .task {
            if app.route == .boot {
                await app.bootstrap()
            }
        }
    }
}

struct BootView: View {
    @EnvironmentObject private var app: AppModel
    @State private var flicker = false

    var body: some View {
        VStack(spacing: 18) {
            Text(app.bootMessage)
                .font(LNTheme.Fonts.brand)
                .foregroundStyle(LNTheme.Colors.ink)
                .opacity(flicker ? 0.55 : 1.0)
            Text("booting deck…")
                .font(LNTheme.Fonts.led)
                .foregroundStyle(LNTheme.Colors.screenBlue)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [
                    LNTheme.Colors.cream,
                    LNTheme.Colors.atmosphere,
                    Color(red: 0.82, green: 0.88, blue: 0.94)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) {
                flicker = true
            }
        }
    }
}
