import SwiftUI
import UIKit

/// Копия участка картинки, которая проигрывает свою анимацию.
///
/// В спокойном состоянии копия точно совпадает с фоном, поэтому шва не видно.
/// При активации она уезжает / поворачивается / масштабируется.
struct AnimatedRegionView: View {
    let region: MotionRegion
    let image: UIImage
    let stageSize: CGSize
    let runID: UUID

    @State private var isActive = false
    @State private var activationTask: Task<Void, Never>?

    private var regionSize: CGSize {
        CGSize(width: max(1, CGFloat(region.rect.width) * stageSize.width),
               height: max(1, CGFloat(region.rect.height) * stageSize.height))
    }

    var body: some View {
        croppedContent
            .frame(width: regionSize.width, height: regionSize.height)
            .scaleEffect(isActive ? CGFloat(region.scale) : 1)
            .rotationEffect(.degrees(isActive ? region.rotation : 0))
            .offset(x: isActive ? CGFloat(region.offsetX) * stageSize.width : 0,
                    y: isActive ? CGFloat(region.offsetY) * stageSize.height : 0)
            .animation(region.curve.animation(duration: region.duration), value: isActive)
            .position(x: CGFloat(region.rect.midX) * stageSize.width,
                      y: CGFloat(region.rect.midY) * stageSize.height)
            .onChange(of: runID) { _, _ in restart() }
            .onAppear { restart() }
            .onDisappear { activationTask?.cancel() }
    }

    /// Вырезает участок фоновой картинки без изменения масштаба.
    private var croppedContent: some View {
        Color.clear
            .frame(width: regionSize.width, height: regionSize.height)
            .overlay(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: stageSize.width, height: stageSize.height)
                    .offset(x: -CGFloat(region.rect.minX) * stageSize.width,
                            y: -CGFloat(region.rect.minY) * stageSize.height)
            }
            .clipped()
    }

    /// Мгновенно возвращает область в исходное состояние и запускает анимацию заново.
    private func restart() {
        activationTask?.cancel()

        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isActive = false
        }

        activationTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(30))
            guard !Task.isCancelled else { return }
            isActive = true
        }
    }
}
