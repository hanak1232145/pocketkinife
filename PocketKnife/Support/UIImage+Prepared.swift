import UIKit

extension UIImage {
    /// Уменьшает картинку до разумного размера перед сохранением,
    /// чтобы не держать в памяти фото на 48 Мп.
    func preparedForStorage(maxDimension: CGFloat) -> UIImage {
        let longestSide = max(size.width, size.height)
        guard longestSide > maxDimension, longestSide > 0 else { return self }

        let ratio = maxDimension / longestSide
        let target = CGSize(width: max(1, (size.width * ratio).rounded(.down)),
                            height: max(1, (size.height * ratio).rounded(.down)))

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = false

        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
