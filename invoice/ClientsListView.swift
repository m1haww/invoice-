import SwiftUI

struct ClientsListView: View {
    @EnvironmentObject var store: AppStore
    @State private var search: String = ""
    @State private var showAdd: Bool = false
    @State private var editingClient: Client? = nil

    var filtered: [Client] {
        guard !search.isEmpty else { return store.clients }
        return store.clients.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(String(localized: "clients.title"))
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                    .foregroundColor(Theme.primaryText)
                                Text(String(format: String(localized: "clients.count"), store.clients.count))
                                    .font(.system(size: 13))
                                    .foregroundColor(Theme.secondaryText)
                            }
                            Spacer()
                            Button {
                                showAdd = true
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Theme.greenGradient)
                                        .frame(width: 40, height: 40)
                                        .shadow(color: Theme.green.opacity(0.4), radius: 8, x: 0, y: 4)
                                    Image(systemName: "plus")
                                        .font(.system(size: 17, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .padding(.top, 4)

                        SearchField(text: $search, placeholder: String(localized: "clients.search.placeholder"))

                        if filtered.isEmpty {
                            VStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(Theme.greenSoft).frame(width: 88, height: 88)
                                    Image(systemName: "person.2")
                                        .font(.system(size: 36, weight: .light))
                                        .foregroundColor(Theme.green)
                                }
                                Text(search.isEmpty ? String(localized: "clients.empty.title") : String(localized: "clients.nomatches.title"))
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                    .foregroundColor(Theme.primaryText)
                                Text(search.isEmpty ? String(localized: "clients.empty.subtitle") : String(localized: "clients.nomatches.subtitle"))
                                    .font(.system(size: 14))
                                    .foregroundColor(Theme.secondaryText)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 60)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(filtered) { client in
                                    Button {
                                        editingClient = client
                                    } label: {
                                        ClientRowCard(client: client)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Color.clear.frame(height: 24)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .sheet(isPresented: $showAdd) {
                AddEditClientView(existing: nil) { _ in }
            }
            .sheet(item: $editingClient) { c in
                AddEditClientView(existing: c) { _ in }
            }
        }
    }
}

struct ClientRowCard: View {
    let client: Client

    private var initials: String {
        let parts = client.name.split(separator: " ")
        let first = parts.first.map { String($0.prefix(1)) } ?? ""
        let second = parts.count > 1 ? String(parts[1].prefix(1)) : ""
        return (first + second).uppercased()
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                Circle()
                    .fill(Theme.greenGradient)
                    .frame(width: 48, height: 48)
                Text(initials.isEmpty ? "?" : initials)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(client.name)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.primaryText)

                if !client.email.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "envelope.fill")
                            .font(.system(size: 10))
                            .foregroundColor(Theme.accent)
                        Text(client.email).font(.system(size: 12)).foregroundColor(Theme.secondaryText)
                    }
                }
                if !client.phone.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "phone.fill")
                            .font(.system(size: 10))
                            .foregroundColor(Theme.green)
                        Text(client.phone).font(.system(size: 12)).foregroundColor(Theme.secondaryText)
                    }
                }
                if !client.address.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 10))
                            .foregroundColor(Theme.warning)
                        Text(client.address)
                            .font(.system(size: 12))
                            .foregroundColor(Theme.secondaryText)
                            .lineLimit(1)
                    }
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Theme.mutedText)
        }
        .card()
    }
}

struct AddEditClientView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let existing: Client?
    let onSaved: (Client) -> Void

    @State private var name: String = ""
    @State private var email: String = ""
    @State private var phone: String = ""
    @State private var address: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "clients.form.section.name")) {
                    TextField(String(localized: "clients.form.field.name"), text: $name)
                }
                Section(String(localized: "clients.form.section.contact")) {
                    TextField(String(localized: "clients.form.field.email"), text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField(String(localized: "clients.form.field.phone"), text: $phone)
                        .keyboardType(.phonePad)
                    TextField(String(localized: "clients.form.field.address"), text: $address)
                }
                if existing != nil {
                    Section {
                        Button(role: .destructive) {
                            if let e = existing {
                                store.delete(client: e)
                                dismiss()
                            }
                        } label: {
                            Text(String(localized: "clients.form.button.delete"))
                        }
                    }
                }
            }
            .navigationTitle(existing == nil ? String(localized: "clients.title.new") : String(localized: "clients.title.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(String(localized: "common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "common.save")) {
                        var c = existing ?? Client(name: "", email: "", phone: "", address: "")
                        c.name = name
                        c.email = email
                        c.phone = phone
                        c.address = address
                        store.upsert(client: c)
                        onSaved(c)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.green)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let e = existing {
                    name = e.name
                    email = e.email
                    phone = e.phone
                    address = e.address
                }
            }
        }
    }
}
