import SwiftUI

enum LNTheme {
    enum Colors {
        /// Device body
        static let cream = Color(red: 0.93, green: 0.92, blue: 0.89)
        static let body = Color(red: 0.90, green: 0.89, blue: 0.86)
        static let atmosphere = Color(red: 0.88, green: 0.90, blue: 0.92)
        static let ink = Color(red: 0.12, green: 0.12, blue: 0.14)
        static let bezel = Color(red: 0.22, green: 0.23, blue: 0.25)
        static let padDark = Color(red: 0.28, green: 0.29, blue: 0.31)
        static let screenBlue = Color(red: 0.22, green: 0.48, blue: 0.86)
        static let sky = Color(red: 0.35, green: 0.72, blue: 0.95)
        static let royal = Color(red: 0.18, green: 0.32, blue: 0.72)
        static let salmon = Color(red: 0.93, green: 0.55, blue: 0.48)
        static let blush = Color(red: 0.94, green: 0.78, blue: 0.76)
        static let ledText = Color(red: 0.85, green: 0.93, blue: 1.0)
        static let knob = Color(red: 0.25, green: 0.26, blue: 0.28)
    }

    enum Fonts {
        static let brand = Font.system(size: 42, weight: .heavy, design: .rounded)
        static let headline = Font.system(size: 22, weight: .bold, design: .rounded)
        static let body = Font.system(size: 16, weight: .medium, design: .rounded)
        static let caption = Font.system(size: 12, weight: .semibold, design: .rounded)
        static let led = Font.system(size: 20, weight: .bold, design: .monospaced)
        static let ledLarge = Font.system(size: 28, weight: .bold, design: .monospaced)
        static let padLabel = Font.system(size: 11, weight: .bold, design: .rounded)
    }

    enum Spacing {
        static let devicePad: CGFloat = 16
        static let gridGap: CGFloat = 10
    }
}
