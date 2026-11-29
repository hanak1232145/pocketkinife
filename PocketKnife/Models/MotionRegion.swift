import CoreGraphics
import Foundation

/// Одна движущаяся область картинки.
///
/// Геометрия хранится в нормализованных координатах 0...1 относительно
/// отображаемой картинки, поэтому область выглядит одинаково на любом экране.
/// Смещения анимации — тоже доли размера картинки.
struct MotionRegion: Identifiable, Codable, Equatable {
    static let minSize: CGFloat = 0.06
    static let defaultRect = CGRect(x: 0.34, y: 0.34, width: 0.32, height: 0.32)

    var id: UUID
    var name: String

    var x: Double
    var y: Double
    var width: Double
    var height: Double

    /// Смещение по X при активации, в долях ширины картинки (-0.25...0.25).
    var offsetX: Double
    /// Смещение по Y при активации, в долях высоты картинки (-0.25...0.25).
    var offsetY: Double
    /// Поворот в градусах.
    var rotation: Double
    /// Масштаб (0.8...1.3).
    var scale: Double
    /// Длительность в секундах.
    var duration: Double
    var curve: MotionCurve

    init(id: UUID = UUID(),
         name: String = "Область",
         rect: CGRect = MotionRegion.defaultRect,
         offsetX: Double = 0.04,
         offsetY: Double = 0,
         rotation: Double = 0,
         scale: Double = 1.05,
         duration: Double = 0.9,
         curve: MotionCurve = .spring) {
        self.id = id
        self.name = name

        let normalized = rect.normalizedInUnitSquare(minSize: MotionRegion.minSize)
        self.x = Double(normalized.origin.x)
        self.y = Double(normalized.origin.y)
        self.width = Double(normalized.size.width)
        self.height = Double(normalized.size.height)

        self.offsetX = offsetX
        self.offsetY = offsetY
        self.rotation = rotation
        self.scale = scale
        self.duration = duration
        self.curve = curve
    }

    var rect: CGRect {
        get {
            CGRect(x: CGFloat(x), y: CGFloat(y),
                   width: CGFloat(width), height: CGFloat(height))
        }
        set {
            let normalized = newValue.normalizedInUnitSquare(minSize: MotionRegion.minSize)
            x = Double(normalized.origin.x)
            y = Double(normalized.origin.y)
            width = Double(normalized.size.width)
            height = Double(normalized.size.height)
        }
    }

    /// Возвращает область к состоянию «без анимации».
    mutating func resetMotion() {
        offsetX = 0
        offsetY = 0
        rotation = 0
        scale = 1
        duration = 0.9
        curve = .spring
    }

    /// Задаёт ли область хоть какое-то движение.
    var hasMotion: Bool {
        abs(offsetX) > 0.001 || abs(offsetY) > 0.001 || abs(rotation) > 0.1 || abs(scale - 1) > 0.001
    }
}
