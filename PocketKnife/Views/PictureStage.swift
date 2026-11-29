import SwiftUI
import UIKit

/// Сцена: фон и все «живые» области поверх него.
struct PictureStage: View {
    let image: UIImage
    let regions: [MotionRegion]
    let runID: UUID

    var body: some View {
        GeometryReader { proxy in
            let size = CGSize.fitted(image.size, in: proxy.size)

            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: size.width, height: size.height)

                ForEach(regions) { region in
                    AnimatedRegionView(region: region,
                                       image: image,
                                       stageSize: size,
                                       runID: runID)
                }
            }
            .frame(width: size.width, height: size.height)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.6), radius: 24, x: 0, y: 12)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }
}
