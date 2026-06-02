import Foundation
import Combine
import RevenueCat
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var invoices: [Invoice] = [] { didSet { save() } }
    @Published var clients: [Client] = [] { didSet { save() } }
    @Published var business: Business = Business() { didSet { save() } }
    @AppStorage("store.onboarding") var hasSeenOnboarding: Bool = false

    @Published var showPaywall: Bool = false

    let entitlementKey = "U0035 Invoicer Pro"
    private(set) var hasExpiredTrial: Bool = false

    private let invoicesKey = "store.invoices"
    private let clientsKey = "store.clients"
    private let businessKey = "store.business"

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

    func checkSubscriptionStatus() {
        Purchases.shared.getCustomerInfo { [weak self] customerInfo, error in
            guard let self else { return }
            DispatchQueue.main.async {
                let entitlement = customerInfo?.entitlements.all[self.entitlementKey]
                self.business.isPro = entitlement?.isActive == true

                if let expirationDate = entitlement?.expirationDate {
                    self.hasExpiredTrial = !self.business.isPro && expirationDate < Date()
                } else {
                    self.hasExpiredTrial = false
                }
            }
        }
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
    }

    private func save() {
        let d = UserDefaults.standard
        let enc = JSONEncoder()
        if let data = try? enc.encode(invoices) { d.set(data, forKey: invoicesKey) }
        if let data = try? enc.encode(clients) { d.set(data, forKey: clientsKey) }
        if let data = try? enc.encode(business) { d.set(data, forKey: businessKey) }
    }
}
