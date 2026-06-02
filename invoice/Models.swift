import Foundation

struct Currency: Identifiable, Codable, Hashable {
    var id: String { code }
    let code: String
    let name: String
    let symbol: String
    let flag: String
    let region: Region

    enum Region: String, Codable, CaseIterable {
        case americas = "Americas"
        case asia = "Asian Currencies"
        case europe = "European Currencies"
        case other = "Other"

        var title: String {
            switch self {
            case .americas: return String(localized: "currency.region.americas")
            case .asia: return String(localized: "currency.region.asia")
            case .europe: return String(localized: "currency.region.europe")
            case .other: return String(localized: "currency.region.other")
            }
        }
    }

    static let all: [Currency] = [
        Currency(code: "USD", name: "US Dollar", symbol: "$", flag: "🇺🇸", region: .americas),
        Currency(code: "ARS", name: "Argentine Peso", symbol: "$", flag: "🇦🇷", region: .americas),
        Currency(code: "BRL", name: "Brazilian Real", symbol: "R$", flag: "🇧🇷", region: .americas),
        Currency(code: "CLP", name: "Chilean Peso", symbol: "$", flag: "🇨🇱", region: .americas),
        Currency(code: "COP", name: "Colombian Peso", symbol: "$", flag: "🇨🇴", region: .americas),
        Currency(code: "MXN", name: "Mexican Peso", symbol: "$", flag: "🇲🇽", region: .americas),
        Currency(code: "PEN", name: "Peruvian Sol", symbol: "S/", flag: "🇵🇪", region: .americas),
        Currency(code: "UYU", name: "Uruguayan Peso", symbol: "$U", flag: "🇺🇾", region: .americas),
        Currency(code: "CAD", name: "Canadian Dollar", symbol: "C$", flag: "🇨🇦", region: .americas),

        Currency(code: "EUR", name: "Euro", symbol: "€", flag: "🇪🇺", region: .europe),
        Currency(code: "GBP", name: "British Pound Sterling", symbol: "£", flag: "🇬🇧", region: .europe),
        Currency(code: "CHF", name: "Swiss Franc", symbol: "CHF", flag: "🇨🇭", region: .europe),
        Currency(code: "SEK", name: "Swedish Krona", symbol: "kr", flag: "🇸🇪", region: .europe),
        Currency(code: "NOK", name: "Norwegian Krone", symbol: "kr", flag: "🇳🇴", region: .europe),
        Currency(code: "DKK", name: "Danish Krone", symbol: "kr", flag: "🇩🇰", region: .europe),
        Currency(code: "PLN", name: "Polish Zloty", symbol: "zł", flag: "🇵🇱", region: .europe),

        Currency(code: "JPY", name: "Japanese Yen", symbol: "¥", flag: "🇯🇵", region: .asia),
        Currency(code: "CNY", name: "Chinese Yuan", symbol: "¥", flag: "🇨🇳", region: .asia),
        Currency(code: "INR", name: "Indian Rupee", symbol: "₹", flag: "🇮🇳", region: .asia),
        Currency(code: "HKD", name: "Hong Kong Dollar", symbol: "HK$", flag: "🇭🇰", region: .asia),
        Currency(code: "SGD", name: "Singapore Dollar", symbol: "S$", flag: "🇸🇬", region: .asia),
        Currency(code: "KRW", name: "South Korean Won", symbol: "₩", flag: "🇰🇷", region: .asia),
        Currency(code: "THB", name: "Thai Baht", symbol: "฿", flag: "🇹🇭", region: .asia),

        Currency(code: "AUD", name: "Australian Dollar", symbol: "A$", flag: "🇦🇺", region: .other),
        Currency(code: "NZD", name: "New Zealand Dollar", symbol: "NZ$", flag: "🇳🇿", region: .other),
        Currency(code: "ZAR", name: "South African Rand", symbol: "R", flag: "🇿🇦", region: .other),
        Currency(code: "AED", name: "UAE Dirham", symbol: "د.إ", flag: "🇦🇪", region: .other),
    ]

    static func with(code: String) -> Currency {
        all.first { $0.code == code } ?? all[0]
    }
}

struct Client: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var email: String
    var phone: String
    var address: String
}

struct InvoiceItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var quantity: Double
    var price: Double

    var amount: Double { quantity * price }
}

struct Business: Codable {
    var name: String = "User"
    var contact: String = ""
    var phone: String = ""
    var email: String = ""
    var address: String = ""
    var isPro: Bool = false

    var initial: String {
        name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "U"
    }
}

enum InvoiceStatus: String, Codable {
    case unpaid, paid, overdue

    var label: String {
        switch self {
        case .unpaid: return String(localized: "status.unpaid")
        case .paid: return String(localized: "status.paid")
        case .overdue: return String(localized: "status.overdue")
        }
    }
}

struct Invoice: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var number: Int
    var issued: Date = Date()
    var due: Date? = nil
    var currencyCode: String = "USD"
    var clientId: UUID? = nil
    var items: [InvoiceItem] = []
    var discount: Double = 0
    var tax: Double = 0
    var status: InvoiceStatus = .unpaid

    var subtotal: Double { items.reduce(0) { $0 + $1.amount } }
    var total: Double {
        let afterDiscount = subtotal - discount
        return afterDiscount + (afterDiscount * tax / 100)
    }
}
