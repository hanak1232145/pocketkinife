import PhotosUI
import SwiftUI
import UIKit

/// Экран редактора: загрузка фона, добавление и настройка рамок.
struct EditorScreen: View {
    @EnvironmentObject private var store: ProjectStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedID: UUID?
    @State private var showFrames = true
    @State private var photoItem: PhotosPickerItem?
    @State private var isLoadingPhoto = false
    @State private var isPreviewing = false
    @State private var previewRunID = UUID()
    @State private var previewTask: Task<Void, Never>?

    private var selectedIndex: Int? {
        guard let selectedID else { return nil }
        return store.regions.firstIndex { $0.id == selectedID }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                canvas
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                Divider()
                    .overlay { Color.white.opacity(0.08) }

                controls
                    .frame(maxHeight: 380)
            }
            .background(Color(white: 0.07).ignoresSafeArea())
            .navigationTitle("Редактор")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Готово") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Image(systemName: "photo.badge.plus")
                    }
                    .accessibilityLabel("Загрузить картинку")
                }
            }
            .toolbarBackground(Color(white: 0.07), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .onChange(of: photoItem) { _, item in
            loadPhoto(item)
        }
        .onAppear {
            if selectedID == nil {
                selectedID = store.regions.first?.id
            }
        }
        .onDisappear {
            previewTask?.cancel()
        }
    }

    // MARK: - Сцена

    @ViewBuilder
    private var canvas: some View {
        if let image = store.image {
            GeometryReader { proxy in
                let size = CGSize.fitted(image.size, in: proxy.size)

                ZStack {
                    Image(uiImage: image)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: size.width, height: size.height)

                    if isPreviewing {
                        ForEach(store.regions) { region in
                            AnimatedRegionView(region: region,
                                               image: image,
                                               stageSize: size,
                                               runID: previewRunID)
                        }
                    } else {
                        ForEach($store.regions) { $region in
                            EditableRegion(region: $region,
                                           stageSize: size,
                                           isSelected: region.id == selectedID,
                                           showFrame: showFrames,
                                           onSelect: { selectedID = region.id })
                        }
                    }
                }
                .frame(width: size.width, height: size.height)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                }
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
            .padding(16)
        } else {
            emptyCanvas
        }
    }

    private var emptyCanvas: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 46, weight: .light))
                .foregroundStyle(.white.opacity(0.8))

            Text("Загрузите картинку из галереи")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))

            PhotosPicker(selection: $photoItem, matching: .images) {
                Label("Выбрать фото", systemImage: "photo")
            }
            .buttonStyle(.borderedProminent)

            if isLoadingPhoto {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Панель управления

    private var controls: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    Toggle("Показать рамки", isOn: $showFrames)
                        .toggleStyle(.switch)
                        .font(.subheadline)

                    Spacer()

                    Button {
                        playPreview()
                    } label: {
                        Label("Предпросмотр", systemImage: "play.circle")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .disabled(store.regions.isEmpty || isPreviewing)
                }

                if store.image != nil {
                    regionChips
                }

                if let index = selectedIndex {
                    let regionID = store.regions[index].id

                    RegionControls(
                        region: $store.regions[index],
                        onReset: { store.resetRegion(id: regionID) },
                        onDelete: { deleteRegion(id: regionID) }
                    )
                } else if store.image != nil {
                    Text("Выберите рамку на картинке или добавьте новую.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if isLoadingPhoto {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Загружаю фото…")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(16)
        }
    }

    private var regionChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(store.regions) { region in
                    Button {
                        selectedID = region.id
                    } label: {
                        Text(region.name.isEmpty ? "Область" : region.name)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(chipBackground(for: region))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    addRegion()
                } label: {
                    Label("Добавить", systemImage: "plus")
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.white.opacity(0.12))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 1)
        }
    }

    private func chipBackground(for region: MotionRegion) -> Color {
        region.id == selectedID ? Color.accentColor.opacity(0.9) : Color.white.opacity(0.12)
    }

    // MARK: - Действия

    private func addRegion() {
        store.addRegion()
        selectedID = store.regions.last?.id
        showFrames = true
    }

    private func deleteRegion(id: UUID) {
        store.removeRegion(id: id)

        if selectedID == id {
            selectedID = store.regions.first?.id
        }
    }

    private func playPreview() {
        guard !store.regions.isEmpty else { return }

        previewTask?.cancel()
        isPreviewing = true
        previewRunID = UUID()

        let longest = store.regions.map(\.duration).max() ?? 1
        previewTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(longest + 0.4))
            guard !Task.isCancelled else { return }
            isPreviewing = false
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }

        isLoadingPhoto = true

        Task { @MainActor in
            defer { isLoadingPhoto = false }

            guard let data = try? await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }

            store.setImage(image)
            selectedID = store.regions.first?.id
        }
    }
}
