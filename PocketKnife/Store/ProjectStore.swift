import Combine
import Foundation
import UIKit

/// Формат файла проекта на диске.
struct ProjectFile: Codable {
    var version: Int
    var regions: [MotionRegion]
}

/// Хранилище проекта: картинка в Documents/PocketKnife/background.jpg,
/// список областей в Documents/PocketKnife/project.json.
///
/// Изменения областей сохраняются автоматически с небольшой задержкой,
/// поэтому можно свободно тянуть ползунки.
final class ProjectStore: ObservableObject {
    @Published private(set) var image: UIImage?
    @Published var regions: [MotionRegion] = []

    private let folderURL: URL
    private let imageURL: URL
    private let projectURL: URL
    private var saveCancellable: AnyCancellable?

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)

        folderURL = documents.appendingPathComponent("PocketKnife", isDirectory: true)
        try? FileManager.default.createDirectory(at: folderURL,
                                                 withIntermediateDirectories: true,
                                                 attributes: nil)

        imageURL = folderURL.appendingPathComponent("background.jpg")
        projectURL = folderURL.appendingPathComponent("project.json")

        loadFromDisk()

        saveCancellable = $regions
            .dropFirst()
            .debounce(for: .milliseconds(250), scheduler: RunLoop.main)
            .sink { [weak self] regions in
                self?.writeProject(regions)
            }
    }

    // MARK: - Публичное API

    func setImage(_ newImage: UIImage?) {
        guard let newImage else {
            image = nil
            try? FileManager.default.removeItem(at: imageURL)
            return
        }

        let prepared = newImage.preparedForStorage(maxDimension: 2048)
        image = prepared

        if let data = prepared.jpegData(compressionQuality: 0.9) {
            try? data.write(to: imageURL, options: .atomic)
        }
    }

    /// Добавляет новую область со сдвигом, чтобы рамки не накладывались друг на друга.
    func addRegion() {
        let shift = CGFloat(regions.count % 6) * 0.05
        var region = MotionRegion(name: "Область \(regions.count + 1)")
        region.rect = MotionRegion.defaultRect.offsetBy(dx: shift, dy: shift)
        regions.append(region)
    }

    func removeRegion(id: UUID) {
        regions.removeAll { $0.id == id }
    }

    func resetRegion(id: UUID) {
        guard let index = regions.firstIndex(where: { $0.id == id }) else { return }
        regions[index].resetMotion()
    }

    // MARK: - Диск

    private func loadFromDisk() {
        if let data = try? Data(contentsOf: projectURL),
           let file = try? JSONDecoder().decode(ProjectFile.self, from: data) {
            regions = file.regions
        }

        if let data = try? Data(contentsOf: imageURL),
           let loadedImage = UIImage(data: data) {
            image = loadedImage
        }
    }

    private func writeProject(_ regions: [MotionRegion]) {
        let file = ProjectFile(version: 1, regions: regions)
        guard let data = try? JSONEncoder().encode(file) else { return }
        try? data.write(to: projectURL, options: .atomic)
    }
}
