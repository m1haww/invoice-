import SwiftUI

struct InvoicesListView: View {
    @EnvironmentObject var store: AppStore
    @State private var showCreate: Bool = false

    private var totalRevenue: Double {
        store.invoices.filter { $0.status == .paid }.reduce(0) { $0 + $1.total }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header

                        if !store.invoices.isEmpty {
                            summaryCard
                        }

                        if store.invoices.isEmpty {
                            emptyState
                                .padding(.top, 60)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(store.invoices) { inv in
                                    NavigationLink(value: inv) {
                                        InvoiceRowCard(invoice: inv)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Color.clear.frame(height: 110)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                }

                Button {
                    if store.business.isPro {
                        showCreate = true
                    } else {
                        store.showPaywall = true
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                        Text(String(localized: "invoices.button.create"))
                    }
                }
                .buttonStyle(CapsulePillButtonStyle(
                    color: AnyShapeStyle(Theme.greenGradient),
                    shadowColor: Theme.green.opacity(0.45)
                ))
                .padding(.bottom, 14)
            }
            .navigationDestination(for: Invoice.self) { inv in
                InvoiceDetailView(invoiceId: inv.id)
            }
            .sheet(isPresented: $showCreate) {
                CreateEditInvoiceView(existing: nil)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(String(localized: "invoices.title"))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.primaryText)
                Text(String(format: String(localized: "invoices.count"), store.invoices.count))
                    .font(.system(size: 13))
                    .foregroundColor(Theme.secondaryText)
            }
            Spacer()
        }
    }

    private var summaryCard: some View {
        HStack(spacing: 14) {
            statTile(
                icon: "checkmark.seal.fill",
                title: String(localized: "invoices.stat.paid"),
                value: "\(store.invoices.filter { $0.status == .paid }.count)",
                tint: Theme.green
            )
            statTile(
                icon: "clock.fill",
                title: String(localized: "invoices.stat.unpaid"),
                value: "\(store.invoices.filter { $0.status == .unpaid }.count)",
                tint: Theme.warning
            )
        }
    }

    private func statTile(icon: String, title: String, value: String, tint: Color) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(tint.opacity(0.15)).frame(width: 36, height: 36)
                Image(systemName: icon).foregroundColor(tint).font(.system(size: 14, weight: .semibold))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(Theme.secondaryText)
                Text(value)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Theme.primaryText)
            }
            Spacer()
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Theme.greenSoft)
                    .frame(width: 88, height: 88)
                Image(systemName: "doc.text")
                    .font(.system(size: 36, weight: .light))
                    .foregroundColor(Theme.green)
            }
            Text(String(localized: "invoices.empty.title"))
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.primaryText)
            Text(String(localized: "invoices.empty.subtitle"))
                .font(.system(size: 14))
                .foregroundColor(Theme.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

struct InvoiceRowCard: View {
    @EnvironmentObject var store: AppStore
    let invoice: Invoice

    private var currency: Currency { Currency.with(code: invoice.currencyCode) }
    private var clientName: String { store.client(for: invoice.clientId)?.name ?? "—" }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Theme.greenSoft)
                    .frame(width: 48, height: 48)
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Theme.green)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Invoice #\(invoice.number)")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.primaryText)
                    Spacer()
                    Text("\(invoice.currencyCode) \(invoice.total.formattedCurrency(""))")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(invoice.status == .paid ? Theme.green : Theme.primaryText)
                }
                HStack {
                    Text(clientName)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.secondaryText)
                        .lineLimit(1)
                    Spacer()
                    StatusBadge(status: invoice.status)
                }
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.mutedText)
                    Text(invoice.issued.shortDay)
                        .font(.system(size: 12))
                        .foregroundColor(Theme.mutedText)
                    Spacer()
                }
            }
        }
        .card()
    }
}

#Preview {
    InvoicesListView().environmentObject(AppStore())
}
