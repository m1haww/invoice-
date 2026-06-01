import SwiftUI

struct CurrencyListView: View {
    @State private var search: String = ""

    private var filteredAll: [Currency] {
        guard !search.isEmpty else { return Currency.all }
        return Currency.all.filter {
            $0.code.localizedCaseInsensitiveContains(search) ||
            $0.name.localizedCaseInsensitiveContains(search)
        }
    }

    private var grouped: [(Currency.Region, [Currency])] {
        let dict = Dictionary(grouping: filteredAll, by: \.region)
        return Currency.Region.allCases.compactMap { region in
            guard let items = dict[region], !items.isEmpty else { return nil }
            return (region, items)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header

                        SearchField(text: $search, placeholder: "Search currencies...")

                        ForEach(grouped, id: \.0) { region, items in
                            VStack(alignment: .leading, spacing: 12) {
                                CurrencyRegionHeader(region: region, count: items.count)
                                VStack(spacing: 10) {
                                    ForEach(items) { c in
                                        CurrencyRow(currency: c)
                                    }
                                }
                            }
                        }

                        Color.clear.frame(height: 24)
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Currencies")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.primaryText)
                Text("\(Currency.all.count) supported worldwide")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.secondaryText)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(Theme.greenGradient)
                    .frame(width: 44, height: 44)
                    .shadow(color: Theme.green.opacity(0.35), radius: 10, x: 0, y: 5)
                Image(systemName: "globe")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .padding(.top, 4)
    }
}

private struct CurrencyRegionHeader: View {
    let region: Currency.Region
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(CurrencyStyle.gradient(for: region))
                .frame(width: 8, height: 8)
            Text(region.title)
                .font(.system(size: 12, weight: .heavy))
                .tracking(0.9)
                .foregroundColor(Theme.secondaryText)
            Spacer()
            Text("\(count)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(Theme.secondaryText)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.white)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(Color.black.opacity(0.05), lineWidth: 1)
                )
        }
        .padding(.horizontal, 4)
    }
}

struct CurrencyRow: View {
    let currency: Currency

    var body: some View {
        HStack(spacing: 14) {
            CurrencyAvatar(currency: currency)

            VStack(alignment: .leading, spacing: 3) {
                Text(currency.code)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.primaryText)
                Text(currency.name)
                    .font(.system(size: 12))
                    .foregroundColor(Theme.secondaryText)
                    .lineLimit(1)
            }

            Spacer()

            Text(currency.symbol)
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundColor(CurrencyStyle.color(for: currency.region))
                .frame(minWidth: 38, minHeight: 30)
                .padding(.horizontal, 10)
                .background(CurrencyStyle.tint(for: currency.region))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
        .contentShape(Rectangle())
    }
}

private struct CurrencyAvatar: View {
    let currency: Currency

    var body: some View {
        ZStack {
            Circle()
                .fill(CurrencyStyle.gradient(for: currency.region))
                .frame(width: 44, height: 44)
                .shadow(color: CurrencyStyle.color(for: currency.region).opacity(0.30), radius: 6, x: 0, y: 3)
            Text(String(currency.code.prefix(2)))
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .tracking(0.5)
        }
    }
}

enum CurrencyStyle {
    static func color(for region: Currency.Region) -> Color {
        switch region {
        case .americas: return Color(red: 0.13, green: 0.45, blue: 0.92)
        case .europe:   return Color(red: 0.05, green: 0.55, blue: 0.65)
        case .asia:     return Color(red: 0.85, green: 0.35, blue: 0.30)
        case .other:    return Color(red: 0.60, green: 0.35, blue: 0.75)
        }
    }

    static func tint(for region: Currency.Region) -> Color {
        switch region {
        case .americas: return Color(red: 0.88, green: 0.93, blue: 0.99)
        case .europe:   return Color(red: 0.86, green: 0.96, blue: 0.98)
        case .asia:     return Color(red: 1.00, green: 0.92, blue: 0.90)
        case .other:    return Color(red: 0.96, green: 0.92, blue: 0.99)
        }
    }

    static func gradient(for region: Currency.Region) -> LinearGradient {
        let base = color(for: region)
        let dark: Color
        switch region {
        case .americas: dark = Color(red: 0.08, green: 0.28, blue: 0.68)
        case .europe:   dark = Color(red: 0.02, green: 0.30, blue: 0.42)
        case .asia:     dark = Color(red: 0.55, green: 0.18, blue: 0.15)
        case .other:    dark = Color(red: 0.38, green: 0.18, blue: 0.50)
        }
        return LinearGradient(colors: [base, dark], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

struct CurrencyPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCode: String

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(Currency.all) { c in
                            Button {
                                selectedCode = c.code
                                dismiss()
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(CurrencyStyle.gradient(for: c.region))
                                            .frame(width: 38, height: 38)
                                        Text(String(c.code.prefix(2)))
                                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                                            .foregroundColor(.white)
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(c.code)
                                            .font(.system(size: 15, weight: .bold, design: .rounded))
                                            .foregroundColor(Theme.primaryText)
                                        Text(c.name)
                                            .font(.system(size: 12))
                                            .foregroundColor(Theme.secondaryText)
                                    }
                                    Spacer()
                                    Text(c.symbol)
                                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                                        .foregroundColor(CurrencyStyle.color(for: c.region))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(CurrencyStyle.tint(for: c.region))
                                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    if selectedCode == c.code {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(Theme.green)
                                            .font(.system(size: 20))
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(Theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.black.opacity(0.04), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Currency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Theme.green)
                }
            }
        }
    }
}
