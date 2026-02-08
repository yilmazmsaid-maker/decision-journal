import SwiftUI

/// A styled slider for confidence/satisfaction levels (1-10).
struct ConfidenceSlider: View {
    let label: String
    @Binding var value: Double
    var minLabel: String = "Very Uncertain"
    var maxLabel: String = "Very Certain"

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(Int(value))")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(colorForValue)
                    .contentTransition(.numericText())
            }

            Slider(
                value: $value,
                in: 1...10,
                step: 1
            )
            .tint(colorForValue)

            HStack {
                Text(minLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(maxLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var colorForValue: Color {
        switch Int(value) {
        case 1...3: return .red
        case 4...5: return .orange
        case 6...7: return .yellow
        case 8...10: return .green
        default: return .gray
        }
    }
}

// MARK: - Static Confidence Display

struct ConfidenceMeter: View {
    let value: Int
    var maxValue: Int = 10

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...maxValue, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(i <= value ? colorForValue : Color.gray.opacity(0.2))
                    .frame(height: 8)
            }
        }
    }

    private var colorForValue: Color {
        switch value {
        case 1...3: return .red
        case 4...5: return .orange
        case 6...7: return .yellow
        case 8...10: return .green
        default: return .gray
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ConfidenceSlider(label: "Confidence Level", value: .constant(7))
        ConfidenceMeter(value: 7)
        ConfidenceMeter(value: 3)
    }
    .padding()
}
