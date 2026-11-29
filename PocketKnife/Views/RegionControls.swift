import Foundation
import SwiftUI

/// Панель настроек выбранной области.
struct RegionControls: View {
    @Binding var region: MotionRegion
    var onReset: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                TextField("Название области", text: $region.name)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()

                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("Удалить область")
            }

            slider(title: "Смещение по X",
                   value: $region.offsetX,
                   range: -0.25...0.25,
                   text: percentText(region.offsetX))

            slider(title: "Смещение по Y",
                   value: $region.offsetY,
                   range: -0.25...0.25,
                   text: percentText(region.offsetY))

            slider(title: "Поворот",
                   value: $region.rotation,
                   range: -45...45,
                   text: "\(Int(region.rotation.rounded()))°")

            slider(title: "Масштаб",
                   value: $region.scale,
                   range: 0.8...1.3,
                   text: String(format: "×%.2f", region.scale))

            slider(title: "Длительность",
                   value: $region.duration,
                   range: 0.2...2.0,
                   text: String(format: "%.2f с", region.duration))

            VStack(alignment: .leading, spacing: 6) {
                Text("Кривая анимации")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Picker("Кривая анимации", selection: $region.curve) {
                    ForEach(MotionCurve.allCases) { curve in
                        Text(curve.title).tag(curve)
                    }
                }
                .pickerStyle(.segmented)
            }

            Button(action: onReset) {
                Label("Сбросить в исходное положение", systemImage: "arrow.counterclockwise")
                    .font(.subheadline)
            }
            .buttonStyle(.bordered)
        }
    }

    private func percentText(_ value: Double) -> String {
        String(format: "%.0f%%", value * 100)
    }

    private func slider(title: String,
                        value: Binding<Double>,
                        range: ClosedRange<Double>,
                        text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(text)
                    .font(.footnote.monospacedDigit())
            }
            Slider(value: value, in: range)
        }
    }
}
