import SwiftUI

/// Кривая, которой проигрывается анимация области.
enum MotionCurve: String, Codable, CaseIterable, Identifiable {
    case spring
    case easeInOut

    var id: String { rawValue }

    var title: String {
        switch self {
        case .spring: "Пружина"
        case .easeInOut: "Ease In Out"
        }
    }

    func animation(duration: Double) -> Animation {
        switch self {
        case .spring:
            return .spring(response: max(0.25, duration), dampingFraction: 0.6, blendDuration: 0.25)
        case .easeInOut:
            return .easeInOut(duration: max(0.1, duration))
        }
    }
}
