import SwiftUI

struct InvoiceDetailView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let invoiceId: UUID

    @State private var showEdit: Bool = false
    @State private var showShare: Bool = false
    @State private var confirmDelete: Bool = false

    private var invoice: Invoice? { store.invoices.first { $0.id == invoiceId } }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            Group {
                if let invoice {
                    content(invoice)
                } else {
                    Text(String(localized: "invoice.detail.notfound"))
                        .foregroundColor(Theme.secondaryText)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    confirmDelete = true
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(Theme.danger)
                }
            }
            if let inv = invoice {
                ToolbarItem(placement: .principal) {
                    Text("Invoice #\(inv.number)")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
            }
        }
        .alert(String(localized: "invoice.detail.delete.title"), isPresented: $confirmDelete) {
            Button(String(localized: "common.cancel"), role: .cancel) {}
            Button(String(localized: "common.delete"), role: .destructive) {
                if let inv = invoice {
                    store.delete(invoice: inv)
                    dismiss()
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            if let inv = invoice {
                CreateEditInvoiceView(existing: inv)
            }
        }
    }

    private func content(_ inv: Invoice) -> some View {
        let currency = Currency.with(code: inv.currencyCode)
        let client = store.client(for: inv.clientId)

        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                actionButton(icon: "square.and.arrow.up", label: String(localized: "invoice.detail.action.share"), tint: Theme.accent) {
                    showShare = true
                }
                actionButton(icon: "printer", label: String(localized: "invoice.detail.action.print"), tint: Theme.primaryText) {}
                actionButton(icon: "pencil", label: String(localized: "invoice.detail.action.edit"), tint: Theme.green) {
                    showEdit = true
                }
                actionButton(
                    icon: inv.status == .paid ? "checkmark.seal.fill" : "checkmark.seal",
                    label: inv.status == .paid ? String(localized: "invoice.detail.action.paid") : String(localized: "invoice.detail.action.markpaid"),
                    tint: Theme.green
                ) {
                    markPaid(inv)
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.black.opacity(0.04), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 3)
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 14)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Text("1 of 1")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.mutedText)
                        Spacer()
                        StatusBadge(status: inv.status)
                    }

                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.business.name.isEmpty ? String(localized: "business.user.fallback") : store.business.name)
                                .font(.system(size: 22, weight: .semibold, design: .rounded))
                            if !store.business.email.isEmpty {
                                Text(store.business.email)
                                    .font(.system(size: 12))
                                    .foregroundColor(Theme.mutedText)
                            }
                        }
                        Spacer()
                        Text(String(localized: "invoice.detail.header"))
                            .font(.system(size: 18, weight: .heavy))
                            .tracking(2)
                            .foregroundColor(Theme.green)
                    }

                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(String(localized: "invoice.detail.billto"))
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.6)
                                .foregroundColor(Theme.secondaryText)
                            Text(client?.name ?? "—")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Theme.primaryText)
                            if let c = client, !c.email.isEmpty {
                                Text(c.email)
                                    .font(.system(size: 12))
                                    .foregroundColor(Theme.mutedText)
                            }
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(String(localized: "invoice.detail.number"))
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.6)
                                .foregroundColor(Theme.secondaryText)
                            Text("#\(inv.number)")
                                .font(.system(size: 14, weight: .semibold))
                            Text(String(format: String(localized: "invoice.detail.issued"), inv.issued.slashDate))
                                .font(.system(size: 12))
                                .foregroundColor(Theme.mutedText)
                        }
                    }
                    .padding(.top, 4)

                    Rectangle().fill(Theme.separator).frame(height: 1)

                    HStack {
                        Text("#").frame(width: 18, alignment: .leading)
                        Text(String(localized: "invoice.detail.col.description"))
                        Spacer()
                        Text(String(localized: "invoice.detail.col.price")).frame(width: 70, alignment: .trailing)
                        Text(String(localized: "invoice.detail.col.qty")).frame(width: 36, alignment: .trailing)
                        Text(String(localized: "invoice.detail.col.amount")).frame(width: 90, alignment: .trailing)
                    }
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(Theme.secondaryText)

                    VStack(spacing: 10) {
                        ForEach(Array(inv.items.enumerated()), id: \.element.id) { idx, item in
                            HStack {
                                Text("\(idx + 1)")
                                    .frame(width: 18, alignment: .leading)
                                    .foregroundColor(Theme.mutedText)
                                Text(item.name)
                                    .foregroundColor(Theme.primaryText)
                                Spacer()
                                Text(item.price.formattedCurrency(currency.symbol))
                                    .frame(width: 70, alignment: .trailing)
                                    .foregroundColor(Theme.primaryText)
                                Text(item.quantity.trimmedString)
                                    .frame(width: 36, alignment: .trailing)
                                    .foregroundColor(Theme.secondaryText)
                                Text(item.amount.formattedCurrency(currency.symbol))
                                    .frame(width: 90, alignment: .trailing)
                                    .foregroundColor(Theme.primaryText)
                                    .fontWeight(.semibold)
                            }
                            .font(.system(size: 13))
                        }
                    }

                    Rectangle().fill(Theme.separator).frame(height: 1)

                    VStack(spacing: 8) {
                        summaryLine(label: String(localized: "invoice.detail.subtotal"), value: inv.subtotal.formattedCurrency(currency.symbol))
                        if inv.discount > 0 {
                            summaryLine(label: String(localized: "invoice.detail.discount"), value: "−" + inv.discount.formattedCurrency(currency.symbol), valueColor: Theme.danger)
                        }
                        if inv.tax > 0 {
                            summaryLine(label: String(format: String(localized: "invoice.detail.tax"), inv.tax.trimmedString), value: (inv.subtotal - inv.discount > 0 ? (inv.subtotal - inv.discount) * inv.tax / 100 : 0).formattedCurrency(currency.symbol))
                        }
                    }

                    HStack {
                        Text(String(localized: "invoice.detail.total"))
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                        Spacer()
                        Text(inv.total.formattedCurrency(currency.symbol))
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .foregroundColor(Theme.green)
                    }
                    .padding(.top, 6)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 14)
                    .background(Theme.greenSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(20)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.black.opacity(0.04), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }

            Button {
                showShare = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 14, weight: .bold))
                    Text(String(localized: "invoice.detail.send"))
                }
            }
            .buttonStyle(GreenPillButtonStyle())
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: ["Invoice #\(inv.number) — total \(inv.total.formattedCurrency(currency.symbol))"])
        }
    }

    private func summaryLine(label: String, value: String, valueColor: Color = Theme.primaryText) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Theme.secondaryText)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(valueColor)
        }
    }

    private func actionButton(icon: String, label: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(tint)
                }
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(Theme.primaryText)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private func markPaid(_ inv: Invoice) {
        var updated = inv
        updated.status = updated.status == .paid ? .unpaid : .paid
        store.upsert(invoice: updated)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
