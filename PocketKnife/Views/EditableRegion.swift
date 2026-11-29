import SwiftUI

/// Рамка области в редакторе: тянется целиком за тело и за четыре угла.
struct EditableRegion: View {
    @Binding var region: MotionRegion
    let stageSize: CGSize
    let isSelected: Bool
    let showFrame: Bool
    let onSelect: () -> Void

    @State private var moveStartRect: CGRect?
    @State private var resizeStartRect: CGRect?

    private enum Handle: String, CaseIterable, Identifiable {
        case topLeft, topRight, bottomLeft, bottomRight

        var id: String { rawValue }
    }

    private var frameRect: CGRect {
        CGRect(x: CGFloat(region.rect.minX) * stageSize.width,
               y: CGFloat(region.rect.minY) * stageSize.height,
               width: max(CGFloat(region.rect.width) * stageSize.width, 1),
               height: max(CGFloat(region.rect.height) * stageSize.height, 1))
    }

    var body: some View {
        ZStack {
            if showFrame {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(isSelected ? Color.accentColor.opacity(0.12) : Color.white.opacity(0.04))

                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(isSelected ? Color.accentColor : Color.white.opacity(0.85),
                                  style: StrokeStyle(lineWidth: isSelected ? 2 : 1.5,
                                                     dash: isSelected ? [] : [6, 4]))
            }
        }
        .frame(width: frameRect.width, height: frameRect.height)
        .contentShape(Rectangle())
        .gesture(moveGesture)
        .onTapGesture { onSelect() }
        .overlay(alignment: .topLeading) { handleIfNeeded(.topLeft) }
        .overlay(alignment: .topTrailing) { handleIfNeeded(.topRight) }
        .overlay(alignment: .bottomLeading) { handleIfNeeded(.bottomLeft) }
        .overlay(alignment: .bottomTrailing) { handleIfNeeded(.bottomRight) }
        .position(x: frameRect.midX, y: frameRect.midY)
    }

    @ViewBuilder
    private func handleIfNeeded(_ handle: Handle) -> some View {
        if showFrame && isSelected {
            handleView(handle)
        }
    }

    private func handleView(_ handle: Handle) -> some View {
        Circle()
            .fill(Color.white)
            .frame(width: 22, height: 22)
            .overlay {
                Circle().strokeBorder(Color.accentColor, lineWidth: 2)
            }
            .shadow(color: .black.opacity(0.3), radius: 3)
            .contentShape(Circle())
            .gesture(resizeGesture(handle))
    }

    // MARK: - Жесты

    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                if moveStartRect == nil {
                    moveStartRect = region.rect
                    onSelect()
                }
                guard let start = moveStartRect, stageSize.width > 0, stageSize.height > 0 else { return }

                let dx = value.translation.width / stageSize.width
                let dy = value.translation.height / stageSize.height
                region.rect = start.offsetBy(dx: dx, dy: dy)
            }
            .onEnded { _ in
                moveStartRect = nil
            }
    }

    private func resizeGesture(_ handle: Handle) -> some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                if resizeStartRect == nil {
                    resizeStartRect = region.rect
                    onSelect()
                }
                guard let start = resizeStartRect, stageSize.width > 0, stageSize.height > 0 else { return }

                let dx = value.translation.width / stageSize.width
                let dy = value.translation.height / stageSize.height
                region.rect = resizedRect(from: start, handle: handle, dx: dx, dy: dy)
            }
            .onEnded { _ in
                resizeStartRect = nil
            }
    }

    private func resizedRect(from start: CGRect, handle: Handle, dx: CGFloat, dy: CGFloat) -> CGRect {
        var rect = start

        switch handle {
        case .topLeft:
            rect.origin.x += dx
            rect.size.width -= dx
            rect.origin.y += dy
            rect.size.height -= dy
        case .topRight:
            rect.size.width += dx
            rect.origin.y += dy
            rect.size.height -= dy
        case .bottomLeft:
            rect.origin.x += dx
            rect.size.width -= dx
            rect.size.height += dy
        case .bottomRight:
            rect.size.width += dx
            rect.size.height += dy
        }

        return rect.normalizedInUnitSquare(minSize: MotionRegion.minSize)
    }
}
