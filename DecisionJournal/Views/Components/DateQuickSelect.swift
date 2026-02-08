import SwiftUI

/// Quick-select buttons for review date presets alongside a date picker.
struct DateQuickSelect: View {
    @Binding var selectedDate: Date

    private let presets: [(String, Int)] = [
        ("30 days", AppConstants.ReviewPresets.thirtyDays),
        ("90 days", AppConstants.ReviewPresets.ninetyDays),
        ("6 months", AppConstants.ReviewPresets.sixMonths),
        ("1 year", AppConstants.ReviewPresets.oneYear),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DatePicker(
                "Review Date",
                selection: $selectedDate,
                in: Date()...,
                displayedComponents: .date
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(presets, id: \.1) { label, days in
                        Button {
                            withAnimation {
                                selectedDate = Date.daysFromNow(days)
                            }
                        } label: {
                            Text(label)
                                .font(.caption)
                                .fontWeight(.medium)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentColor.opacity(0.1))
                                .foregroundStyle(Color.accentColor)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    DateQuickSelect(selectedDate: .constant(Date.daysFromNow(30)))
        .padding()
}
