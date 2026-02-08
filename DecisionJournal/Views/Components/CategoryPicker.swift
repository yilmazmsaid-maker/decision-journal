import SwiftUI

/// A horizontal scrollable picker for decision categories.
struct CategoryPicker: View {
    @Binding var selection: DecisionCategory

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(DecisionCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        category: category,
                        isSelected: selection == category
                    )
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selection = category
                        }
                    }
                }
            }
            .padding(.horizontal, 1)
        }
    }
}

/// A single category pill/chip.
struct CategoryChip: View {
    let category: DecisionCategory
    var isSelected: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: category.icon)
                .font(.caption2)
            Text(category.rawValue)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(isSelected ? category.color : category.color.opacity(0.1))
        .foregroundStyle(isSelected ? .white : category.color)
        .clipShape(Capsule())
    }
}

/// A small inline tag for displaying a category.
struct CategoryTag: View {
    let category: DecisionCategory

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: category.icon)
                .font(.system(size: 9))
            Text(category.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(category.color.opacity(0.15))
        .foregroundStyle(category.color)
        .clipShape(Capsule())
    }
}

#Preview {
    VStack(spacing: 20) {
        CategoryPicker(selection: .constant(.career))
        HStack {
            CategoryTag(category: .financial)
            CategoryTag(category: .health)
            CategoryTag(category: .career)
        }
    }
    .padding()
}
