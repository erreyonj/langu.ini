import SwiftUI

struct DeviceFrame<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(LNTheme.Spacing.devicePad)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(LNTheme.Colors.body)
                    .shadow(color: .black.opacity(0.18), radius: 18, y: 10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.white.opacity(0.55), lineWidth: 1)
            )
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
    }
}

struct LEDScreen<Content: View>: View {
    var height: CGFloat = 120
    @ViewBuilder var content: () -> Content
    @State private var bootGlow = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LNTheme.Colors.bezel)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    LNTheme.Colors.royal,
                                    LNTheme.Colors.screenBlue,
                                    LNTheme.Colors.sky.opacity(0.9)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .padding(8)
                        .opacity(bootGlow ? 1 : 0.85)
                )

            content()
                .foregroundStyle(LNTheme.Colors.ledText)
                .padding(.horizontal, 22)
                .padding(.vertical, 18)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                bootGlow = true
            }
        }
    }
}

struct MarqueeText: View {
    let text: String
    @State private var offset: CGFloat = 0
    @State private var textWidth: CGFloat = 0
    @State private var containerWidth: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            Text(text)
                .font(LNTheme.Fonts.ledLarge)
                .lineLimit(1)
                .fixedSize()
                .background(
                    GeometryReader { textGeo in
                        Color.clear.preference(key: WidthKey.self, value: textGeo.size.width)
                    }
                )
                .offset(x: offset)
                .onAppear {
                    containerWidth = geo.size.width
                    start()
                }
                .onChange(of: text) { _, _ in
                    offset = geo.size.width
                    start()
                }
        }
        .clipped()
        .onPreferenceChange(WidthKey.self) { textWidth = $0 }
    }

    private func start() {
        offset = containerWidth
        let distance = containerWidth + textWidth + 40
        let duration = max(4.0, Double(distance) / 55.0)
        withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
            offset = -textWidth - 20
        }
    }
}

private struct WidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct MPCPad: View {
    let title: String
    var color: Color = LNTheme.Colors.padDark
    var textColor: Color = .white
    var action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.22, dampingFraction: 0.55)) {
                pressed = true
            }
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.7)) {
                    pressed = false
                }
            }
        }) {
            Text(title)
                .font(LNTheme.Fonts.padLabel)
                .foregroundStyle(textColor)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(color)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.black.opacity(0.25), lineWidth: 1)
                )
                .scaleEffect(pressed ? 0.92 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

struct KnobControl: View {
    let label: String
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...3

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(LNTheme.Colors.knob)
                    .frame(width: 44, height: 44)
                    .shadow(color: .black.opacity(0.25), radius: 3, y: 2)
                Capsule()
                    .fill(LNTheme.Colors.sky)
                    .frame(width: 3, height: 14)
                    .offset(y: -10)
                    .rotationEffect(.degrees((value - range.lowerBound) / (range.upperBound - range.lowerBound) * 270 - 135))
            }
            .gesture(
                DragGesture()
                    .onChanged { drag in
                        let delta = Double(-drag.translation.height) * 0.02
                        value = min(max(value + delta, range.lowerBound), range.upperBound)
                    }
            )
            Text(label)
                .font(LNTheme.Fonts.caption)
                .foregroundStyle(LNTheme.Colors.ink.opacity(0.7))
        }
    }
}

struct ResponseBar: View {
    @Binding var text: String
    var placeholder: String = "type or speak…"
    var isListening: Bool
    var onMicTap: () -> Void
    var onSubmit: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            TextField(placeholder, text: $text)
                .font(LNTheme.Fonts.body)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.85))
                )
                .submitLabel(.go)
                .onSubmit(onSubmit)

            Button(action: onMicTap) {
                Image(systemName: isListening ? "mic.fill" : "mic")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(isListening ? LNTheme.Colors.salmon : LNTheme.Colors.padDark)
                    )
            }
            .buttonStyle(.plain)

            Button(action: onSubmit) {
                Image(systemName: "arrow.right")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(LNTheme.Colors.royal)
                    )
            }
            .buttonStyle(.plain)
        }
    }
}
