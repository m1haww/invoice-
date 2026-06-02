import SwiftUI

struct CreateEditInvoiceView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let existing: Invoice?
    @State private var draft: Invoice
    @State private var showCurrencyPicker = false
    @State private var showClientPicker = false
    @State private var showItemEditor = false
    @State private var editingItem: InvoiceItem? = nil
    @State private var showDiscountSheet = false
    @State private var showTaxSheet = false
    @State private var showDuePicker = false
    @State private var showIssuedPicker = false
    @State private var showNumberSheet = false

    init(existing: Invoice?) {
        self.existing = existing
        _draft = State(initialValue: existing ?? Invoice(number: 1))
    }

    private var currency: Currency { Currency.with(code: draft.currencyCode) }
    private var canSave: Bool { !draft.items.isEmpty }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.white.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        section(title: String(localized: "invoice.edit.section.info")) {
                            VStack(spacing: 0) {
                                pickerRow(label: String(localized: "invoice.edit.field.number"), value: "#\(draft.number)") { showNumberSheet = true }
                                divider
                                pickerRow(label: String(localized: "invoice.edit.field.issued"), value: draft.issued.shortDay) { showIssuedPicker = true }
                                divider
                                pickerRow(label: String(localized: "invoice.edit.field.due"), value: draft.due?.shortDay ?? String(localized: "invoice.edit.field.due.none")) { showDuePicker = true }
                                divider
                                pickerRow(label: String(localized: "invoice.edit.field.currency"), value: draft.currencyCode) { showCurrencyPicker = true }
                                divider
                                pickerRow(label: String(localized: "invoice.edit.field.client"), value: store.client(for: draft.clientId)?.name ?? String(localized: "invoice.edit.field.client.unknown")) { showClientPicker = true }
                            }
                        }

                        section(title: String(localized: "invoice.edit.section.items")) {
                            VStack(spacing: 0) {
                                ForEach(draft.items) { item in
                                    Button {
                                        editingItem = item
                                        showItemEditor = true
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(item.name).font(.system(size: 15, weight: .semibold))
                                                    .foregroundColor(Theme.primaryText)
                                                Text("\(item.quantity.trimmedString) × \(currency.symbol)\(item.price.formattedCurrency(""))")
                                                    .font(.system(size: 13))
                                                    .foregroundColor(Theme.mutedText)
                                            }
                                            Spacer()
                                            Text(item.amount.formattedCurrency(currency.symbol))
                                                .font(.system(size: 15, weight: .semibold))
                                                .foregroundColor(Theme.primaryText)
                                        }
                                        .padding(.vertical, 12)
                                    }
                                    .buttonStyle(.plain)
                                    if item.id != draft.items.last?.id { divider }
                                }

                                if !draft.items.isEmpty { divider }

                                Button {
                                    editingItem = nil
                                    showItemEditor = true
                                } label: {
                                    HStack(spacing: 10) {
                                        ZStack {
                                            Circle().fill(Theme.greenGradient).frame(width: 26, height: 26)
                                            Image(systemName: "plus")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                        Text(String(localized: "invoice.edit.button.additem"))
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(Theme.green)
                                        Spacer()
                                    }
                                    .padding(.vertical, 12)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        section(title: String(localized: "invoice.edit.section.summary")) {
                            VStack(spacing: 0) {
                                infoRow(label: String(localized: "invoice.edit.field.subtotal"), value: draft.subtotal.formattedCurrency(currency.symbol))
                                divider
                                Button { showDiscountSheet = true } label: {
                                    pickerRowContent(label: String(localized: "invoice.edit.field.discount"), value: draft.discount > 0 ? draft.discount.formattedCurrency(currency.symbol) : String(localized: "common.none"))
                                }
                                .buttonStyle(.plain)
                                divider
                                Button { showTaxSheet = true } label: {
                                    pickerRowContent(label: String(localized: "invoice.edit.field.tax"), value: draft.tax > 0 ? "\(draft.tax.trimmedString)%" : String(localized: "common.none"))
                                }
                                .buttonStyle(.plain)
                                divider
                                HStack {
                                    Text(String(localized: "invoice.edit.field.total"))
                                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                                    Spacer()
                                    Text(draft.total.formattedCurrency(currency.symbol))
                                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                                        .foregroundColor(Theme.green)
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 14)
                                .background(Theme.greenSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .padding(.top, 6)
                            }
                        }

                        Color.clear.frame(height: 90)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }

                Group {
                    if canSave {
                        Button {
                            save()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: existing == nil ? "checkmark" : "tray.and.arrow.down.fill")
                                    .font(.system(size: 14, weight: .bold))
                                Text(existing == nil ? String(localized: "invoice.edit.button.create") : String(localized: "invoice.edit.button.save"))
                            }
                        }
                        .buttonStyle(GreenPillButtonStyle())
                    } else {
                        Button {} label: {
                            Text(String(localized: "invoice.edit.button.create"))
                        }
                        .buttonStyle(PrimaryPillButtonStyle(enabled: false))
                        .disabled(true)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .navigationTitle(existing == nil ? String(localized: "invoice.edit.title.new") : String(localized: "invoice.edit.title.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(String(localized: "common.cancel")) { dismiss() }
                }
            }
            .onAppear {
                if existing == nil, draft.number == 1 {
                    draft.number = store.nextInvoiceNumber()
                }
            }
            .sheet(isPresented: $showCurrencyPicker) {
                CurrencyPickerSheet(selectedCode: $draft.currencyCode)
            }
            .sheet(isPresented: $showClientPicker) {
                ClientPickerSheet(selectedId: $draft.clientId)
            }
            .sheet(isPresented: $showItemEditor) {
                ItemEditorSheet(item: editingItem) { result in
                    if let result {
                        if let idx = draft.items.firstIndex(where: { $0.id == result.id }) {
                            draft.items[idx] = result
                        } else {
                            draft.items.append(result)
                        }
                    } else if let editing = editingItem {
                        draft.items.removeAll { $0.id == editing.id }
                    }
                }
            }
            .sheet(isPresented: $showDiscountSheet) {
                NumberInputSheet(title: String(localized: "sheet.discount.title"), value: $draft.discount, suffix: currency.symbol)
            }
            .sheet(isPresented: $showTaxSheet) {
                NumberInputSheet(title: String(localized: "sheet.tax.title"), value: $draft.tax, suffix: "%")
            }
            .sheet(isPresented: $showIssuedPicker) {
                DatePickerSheet(title: String(localized: "sheet.issued.title"), date: Binding(get: { draft.issued }, set: { draft.issued = $0 }))
            }
            .sheet(isPresented: $showDuePicker) {
                DatePickerSheet(title: String(localized: "sheet.due.title"), date: Binding(get: { draft.due ?? Date() }, set: { draft.due = $0 }), allowClear: true) {
                    draft.due = nil
                }
            }
            .sheet(isPresented: $showNumberSheet) {
                IntInputSheet(title: String(localized: "sheet.invoicenumber.title"), value: $draft.number)
            }
        }
    }

    private func save() {
        store.upsert(invoice: draft)
        dismiss()
    }

    private var divider: some View {
        Rectangle().fill(Theme.separator).frame(height: 1)
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: title)
            content()
        }
    }

    private func pickerRow(label: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            pickerRowContent(label: label, value: value)
        }
        .buttonStyle(.plain)
    }

    private func pickerRowContent(label: String, value: String) -> some View {
        HStack {
            Text(label).font(.system(size: 15)).foregroundColor(Theme.primaryText)
            Spacer()
            Text(value).font(.system(size: 15)).foregroundColor(Theme.secondaryText)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.mutedText)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label).font(.system(size: 15)).foregroundColor(Theme.primaryText)
            Spacer()
            Text(value).font(.system(size: 15)).foregroundColor(Theme.secondaryText)
        }
        .padding(.vertical, 14)
    }
}

struct ClientPickerSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedId: UUID?
    @State private var search: String = ""
    @State private var showAdd: Bool = false

    var filtered: [Client] {
        guard !search.isEmpty else { return store.clients }
        return store.clients.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                SearchField(text: $search, placeholder: String(localized: "clients.search.placeholder"))
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                List {
                    ForEach(filtered) { c in
                        Button {
                            selectedId = c.id
                            dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(c.name).font(.system(size: 15, weight: .semibold))
                                    if !c.email.isEmpty {
                                        Text(c.email).font(.system(size: 13)).foregroundColor(Theme.mutedText)
                                    }
                                }
                                Spacer()
                                if selectedId == c.id {
                                    Image(systemName: "checkmark").foregroundColor(Theme.accent)
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle(String(localized: "client.picker.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(String(localized: "common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                    } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddEditClientView(existing: nil) { new in
                    selectedId = new.id
                }
            }
        }
    }
}

struct ItemEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    let item: InvoiceItem?
    let onSave: (InvoiceItem?) -> Void

    @State private var name: String = ""
    @State private var quantity: String = "1"
    @State private var price: String = "0"

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(String(localized: "item.editor.field.description"), text: $name)
                    TextField(String(localized: "item.editor.field.quantity"), text: $quantity)
                        .keyboardType(.decimalPad)
                    TextField(String(localized: "item.editor.field.price"), text: $price)
                        .keyboardType(.decimalPad)
                }
                if item != nil {
                    Section {
                        Button(role: .destructive) {
                            onSave(nil)
                            dismiss()
                        } label: {
                            Text(String(localized: "item.editor.button.delete"))
                        }
                    }
                }
            }
            .navigationTitle(item == nil ? String(localized: "item.editor.title.new") : String(localized: "item.editor.title.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(String(localized: "common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "common.save")) {
                        let q = Double(quantity.replacingOccurrences(of: ",", with: ".")) ?? 0
                        let p = Double(price.replacingOccurrences(of: ",", with: ".")) ?? 0
                        var result = item ?? InvoiceItem(name: "", quantity: 0, price: 0)
                        result.name = name.isEmpty ? "Item" : name
                        result.quantity = q
                        result.price = p
                        onSave(result)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                if let item {
                    name = item.name
                    quantity = item.quantity.trimmedString
                    price = item.price.trimmedString
                }
            }
        }
    }
}

struct NumberInputSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    @Binding var value: Double
    let suffix: String
    @State private var text: String = ""

    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    TextField("0", text: $text)
                        .keyboardType(.decimalPad)
                    Text(suffix).foregroundColor(Theme.mutedText)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(String(localized: "common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "common.save")) {
                        value = Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0
                        dismiss()
                    }
                }
            }
            .onAppear { text = value > 0 ? value.trimmedString : "" }
        }
    }
}

struct IntInputSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    @Binding var value: Int
    @State private var text: String = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Number", text: $text)
                    .keyboardType(.numberPad)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        if let v = Int(text), v > 0 { value = v }
                        dismiss()
                    }
                }
            }
            .onAppear { text = "\(value)" }
        }
    }
}

struct DatePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    @Binding var date: Date
    var allowClear: Bool = false
    var onClear: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            VStack {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                Spacer()
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "common.done")) { dismiss() }
                }
                if allowClear {
                    ToolbarItem(placement: .bottomBar) {
                        Button(String(localized: "common.clear")) {
                            onClear?()
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
