import UIKit

enum ChessHaptics {
    static func select() {
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func move() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func capture() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func illegal() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    static func check() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }

    static func gameOver() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func lessonSuccess() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.9)
    }

    static func lessonHint() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
