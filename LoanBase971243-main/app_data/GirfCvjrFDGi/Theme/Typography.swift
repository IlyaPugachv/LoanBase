import SwiftUI

enum TextStyle {
    case titleLarge
    case titleMedium
    case body
    case caption
    case chip
    case button

    var font: Font {
        switch self {
        case .titleLarge:
            return .system(size: 28, weight: .semibold, design: .rounded)
        case .titleMedium:
            return .system(size: 20, weight: .semibold, design: .rounded)
        case .body:
            return .system(size: 16, weight: .regular, design: .rounded)
        case .caption:
            return .system(size: 13, weight: .regular, design: .rounded)
        case .chip:
            return .system(size: 13, weight: .semibold, design: .rounded)
        case .button:
            return .system(size: 16, weight: .semibold, design: .rounded)
        }
    }

    var lineSpacing: CGFloat {
        switch self {
        case .titleLarge:
            return 2
        case .titleMedium:
            return 1
        case .body:
            return 2
        case .caption, .chip, .button:
            return 1
        }
    }
}

extension Text {
    func textStyle(_ style: TextStyle) -> some View {
        self
            .font(style.font)
            .lineSpacing(style.lineSpacing)
    }
}
