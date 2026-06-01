import Foundation
import Combine

@MainActor
final class AppStore: ObservableObject {
    @Published var invoices: [Invoice] = [] { didSet { save() } }
    @Published var clients: [Client] = [] { didSet { save() } }
    @Published var business: Business = Business() { didSet { save() } }
    @Published var hasSeenOnboarding: Bool = false { didSet { save() } }

    private let invoicesKey = "store.invoices"
    private let clientsKey = "store.clients"
    private let businessKey = "store.business"
    private let onboardingKey = "store.onboarding"

    init() {
        load()
    }

    func client(for id: UUID?) -> Client? {
        guard let id else { return nil }
        return clients.first { $0.id == id }
    }

    func nextInvoiceNumber() -> Int {
        (invoices.map(\.number).max() ?? 0) + 1
    }

    func upsert(invoice: Invoice) {
        if let idx = invoices.firstIndex(where: { $0.id == invoice.id }) {
            invoices[idx] = invoice
        } else {
            invoices.insert(invoice, at: 0)
        }
    }

    func delete(invoice: Invoice) {
        invoices.removeAll { $0.id == invoice.id }
    }

    func upsert(client: Client) {
        if let idx = clients.firstIndex(where: { $0.id == client.id }) {
            clients[idx] = client
        } else {
            clients.append(client)
        }
    }

    func delete(client: Client) {
        clients.removeAll { $0.id == client.id }
    }

    private func load() {
        let d = UserDefaults.standard
        let dec = JSONDecoder()
        if let data = d.data(forKey: invoicesKey), let v = try? dec.decode([Invoice].self, from: data) {
            invoices = v
        }
        if let data = d.data(forKey: clientsKey), let v = try? dec.decode([Client].self, from: data) {
            clients = v
        }
        if let data = d.data(forKey: businessKey), let v = try? dec.decode(Business.self, from: data) {
            business = v
        }
        hasSeenOnboarding = d.bool(forKey: onboardingKey)
    }

    private func save() {
        let d = UserDefaults.standard
        let enc = JSONEncoder()
        if let data = try? enc.encode(invoices) { d.set(data, forKey: invoicesKey) }
        if let data = try? enc.encode(clients) { d.set(data, forKey: clientsKey) }
        if let data = try? enc.encode(business) { d.set(data, forKey: businessKey) }
        d.set(hasSeenOnboarding, forKey: onboardingKey)
    }
}
