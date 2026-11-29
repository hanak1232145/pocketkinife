import CoreGraphics

extension CGSize {
    /// Вписывает размер контента в bounds с сохранением пропорций.
    static func fitted(_ content: CGSize, in bounds: CGSize) -> CGSize {
        guard content.width > 0, content.height > 0,
              bounds.width > 0, bounds.height > 0 else { return .zero }

        let scale = min(bounds.width / content.width, bounds.height / content.height)
        return CGSize(width: (content.width * scale).rounded(.down),
                      height: (content.height * scale).rounded(.down))
    }
}

extension CGRect {
    /// Приводит прямоугольник к единичному квадрату: не даёт уехать за края
    /// и не даёт уменьшиться меньше minSize.
    func normalizedInUnitSquare(minSize: CGFloat = 0.06) -> CGRect {
        var result = self
        result.size.width = min(max(minSize, result.size.width), 1)
        result.size.height = min(max(minSize, result.size.height), 1)
        result.origin.x = min(max(0, result.origin.x), 1 - result.size.width)
        result.origin.y = min(max(0, result.origin.y), 1 - result.size.height)
        return result
    }
}
