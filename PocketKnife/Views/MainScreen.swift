import SwiftUI

/// Главный экран: показывает картинку и проигрывает анимацию при каждом
/// возвращении приложения в активное состояние.
struct MainScreen: View {
    @EnvironmentObject private var store: ProjectStore
    @Environment(\.scenePhase) private var scenePhase

    @State private var runID = UUID()
    @State private var isEditorPresented = false

    var body: some View {
        ZStack {
            background
            content

            VStack {
                topBar
                Spacer()
                if store.image != nil {
                    actionBar
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .onAppear { replay() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                replay()
            }
        }
        .fullScreenCover(isPresented: $isEditorPresented, onDismiss: { replay() }) {
            EditorScreen()
        }
    }

    // MARK: - Слои

    private var background: some View {
        LinearGradient(colors: [Color(white: 0.14), Color.black],
                       startPoint: .topLeading,
                       endPoint: .bottomTrailing)
            .ignoresSafeArea()
    }

    @ViewBuilder
    private var content: some View {
        if let image = store.image {
            PictureStage(image: image, regions: store.regions, runID: runID)
                .padding(.horizontal, 16)
                .padding(.top, 80)
                .padding(.bottom, 116)
        } else {
            EmptyStateView { isEditorPresented = true }
        }
    }

    private var topBar: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text("PocketKnife")
                    .font(.title3.weight(.semibold))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()

            Button {
                isEditorPresented = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.title3)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .accessibilityLabel("Открыть редактор")
        }
        .foregroundStyle(.white)
    }

    private var actionBar: some View {
        HStack(spacing: 12) {
            Button {
                replay()
            } label: {
                Label("Проиграть", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button {
                isEditorPresented = true
            } label: {
                Label("Рамки", systemImage: "square.dashed")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.white)
            .controlSize(.large)
        }
    }

    private var subtitle: String {
        guard store.image != nil else { return "Сначала загрузите фон в редакторе" }
        let count = store.regions.count
        return count == 0 ? "Областей пока нет" : "\(count) движущихся областей"
    }

    // MARK: - Действия

    /// Меняем runID — все области перезапускают свою анимацию.
    private func replay() {
        runID = UUID()
    }
}

struct EmptyStateView: View {
    var onOpenEditor: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "sparkles.rectangle.stack")
                .font(.system(size: 54, weight: .light))
                .foregroundStyle(.white.opacity(0.85))

            Text("Пока нет картинки")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)

            Text("Загрузите фон из галереи и отметьте области, которые должны оживать при открытии приложения.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.7))
                .frame(maxWidth: 320)

            Button("Открыть редактор", action: onOpenEditor)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.top, 4)
        }
        .padding(28)
    }
}
