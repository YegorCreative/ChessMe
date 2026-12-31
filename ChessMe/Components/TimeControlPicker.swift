import SwiftUI

struct TimeControlPicker: View {
    @Binding var selection: TimeControl?
    @State private var showsCustom = false
    @State private var customMinutes = 7
    @State private var customIncrement = 3
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isCustom: Bool {
        guard let selection else { return false }
        return !TimeControl.presets.contains(selection)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Time control", systemImage: "timer")
                .font(.system(.headline, design: .rounded, weight: .bold))
                .chessPrimaryText()

            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(), spacing: 8),
                    count: dynamicTypeSize.isAccessibilitySize ? 2 : 4
                ),
                spacing: 8
            ) {
                option(title: "Untimed", subtitle: "No clock", selected: selection == nil) {
                    selection = nil
                    showsCustom = false
                }
                ForEach(TimeControl.presets, id: \.self) { control in
                    option(title: control.title, subtitle: control.category, selected: selection == control && !showsCustom) {
                        selection = control
                        showsCustom = false
                    }
                }
                option(
                    title: isCustom ? (selection?.title ?? "Custom") : "Custom",
                    subtitle: "Your time",
                    selected: isCustom || showsCustom
                ) {
                    if let selection {
                        customMinutes = max(1, Int((selection.initialSeconds / 60).rounded()))
                        customIncrement = min(60, Int(selection.incrementSeconds))
                    }
                    showsCustom = true
                    applyCustom()
                }
            }

            if showsCustom {
                VStack(spacing: 12) {
                    Stepper(value: $customMinutes, in: 1...180) {
                        Text("Minutes: \(customMinutes)")
                            .chessPrimaryText()
                    }
                    Stepper(value: $customIncrement, in: 0...60) {
                        Text("Increment: \(customIncrement) sec")
                            .chessPrimaryText()
                    }
                }
                .padding(14)
                .chessGlassCard(cornerRadius: 16)
                .onChange(of: customMinutes) { _, _ in applyCustom() }
                .onChange(of: customIncrement) { _, _ in applyCustom() }
            }

            Text(description)
                .font(.footnote)
                .chessSupportingText()
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var description: String {
        guard let selection else {
            return "Play without a timer, or choose how much time each player gets."
        }
        let minutes = Int((selection.initialSeconds / 60).rounded())
        let increment = Int(selection.incrementSeconds)
        if increment == 0 {
            return "Each player has \(minutes) min. No time is added after a move."
        }
        return "Each player has \(minutes) min, plus \(increment) sec after every move."
    }

    private func applyCustom() {
        selection = TimeControl(minutes: Double(customMinutes), increment: Double(customIncrement))
    }

    private func option(title: String, subtitle: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Text(title)
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .minimumScaleFactor(0.65)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption2.weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(selected ? ChessTheme.deepTeal : .white)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(
                        selected
                            ? LinearGradient(colors: [.white, Color(chessHex: 0xBDF5ED)], startPoint: .top, endPoint: .bottom)
                            : LinearGradient(colors: [.white.opacity(0.15), .black.opacity(0.08)], startPoint: .top, endPoint: .bottom)
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(.white.opacity(selected ? 0.9 : 0.2), lineWidth: 1)
            }
        }
        .buttonStyle(ChessPressButtonStyle())
        .accessibilityLabel("\(title), \(subtitle)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
