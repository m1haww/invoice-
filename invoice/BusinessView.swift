import SwiftUI

struct BusinessView: View {
    @EnvironmentObject var store: AppStore
    @State private var showEdit = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        Text(String(localized: "business.title"))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.primaryText)
                            .padding(.top, 4)

                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Theme.avatarGradient)
                                    .frame(width: 108, height: 108)
                                    .shadow(color: Theme.green.opacity(0.3), radius: 18, x: 0, y: 8)
                                Text(store.business.initial)
                                    .font(.system(size: 42, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                if store.business.isPro {
                                    Circle()
                                        .fill(Theme.warning)
                                        .frame(width: 28, height: 28)
                                        .overlay(
                                            Image(systemName: "crown.fill")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white)
                                        )
                                        .overlay(Circle().stroke(Color.white, lineWidth: 3))
                                        .offset(x: 38, y: 38)
                                }
                            }
                            VStack(spacing: 2) {
                                Text(store.business.name.isEmpty ? String(localized: "business.user.fallback") : store.business.name)
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(Theme.primaryText)
                                if !store.business.email.isEmpty {
                                    Text(store.business.email)
                                        .font(.system(size: 13))
                                        .foregroundColor(Theme.secondaryText)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)

                        if !store.business.isPro {
                            Button {
                                store.showPaywall = true
                            } label: {
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle().fill(Theme.warning.opacity(0.2)).frame(width: 34, height: 34)
                                        Image(systemName: "bolt.fill")
                                            .foregroundColor(Theme.warning)
                                            .font(.system(size: 15, weight: .bold))
                                    }
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(String(localized: "business.unlock.title"))
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                        Text(String(localized: "business.unlock.subtitle"))
                                            .font(.system(size: 11))
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    Spacer()
                                    ZStack {
                                        Circle().fill(Theme.green).frame(width: 32, height: 32)
                                        Image(systemName: "arrow.right")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Theme.unlockGradient)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .shadow(color: .black.opacity(0.18), radius: 14, x: 0, y: 6)
                            }
                            .buttonStyle(.plain)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: String(localized: "business.section.info"))
                            VStack(spacing: 0) {
                                infoRow(icon: "person.fill", color: Theme.green, label: String(localized: "business.info.contact"), value: valueOrNone(store.business.contact))
                                divider
                                infoRow(icon: "phone.fill", color: Theme.accent, label: String(localized: "business.info.phone"), value: valueOrNone(store.business.phone))
                                divider
                                infoRow(icon: "envelope.fill", color: Theme.warning, label: String(localized: "business.info.email"), value: valueOrNone(store.business.email))
                                divider
                                infoRow(icon: "mappin.circle.fill", color: Theme.danger, label: String(localized: "business.info.address"), value: valueOrNone(store.business.address))
                                divider
                                infoRow(
                                    icon: store.business.isPro ? "crown.fill" : "sparkles",
                                    color: store.business.isPro ? Theme.warning : Theme.green,
                                    label: String(localized: "business.info.subscription"),
                                    value: store.business.isPro ? String(localized: "business.info.subscription.pro") : String(localized: "business.info.subscription.free")
                                )
                            }
                            .card(padding: 0)
                        }

                        HStack {
                            Spacer()
                            Button {
                                showEdit = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "pencil")
                                        .font(.system(size: 13, weight: .bold))
                                    Text(String(localized: "business.button.edit"))
                                }
                            }
                            .buttonStyle(CapsulePillButtonStyle(
                                color: AnyShapeStyle(Theme.greenGradient),
                                shadowColor: Theme.green.opacity(0.45)
                            ))
                            Spacer()
                        }
                        .padding(.top, 4)

                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: String(localized: "business.section.legal"))
                            VStack(spacing: 0) {
                                legalRow(icon: "lock.shield.fill", color: Theme.accent, label: String(localized: "business.legal.privacy"), url: "https://www.termsfeed.com/live/38c9cb63-6bb5-49d8-a2e1-38f3e11dc297")
                                Rectangle().fill(Theme.separator).frame(height: 1).padding(.leading, 56)
                                legalRow(icon: "doc.text.fill", color: Theme.green, label: String(localized: "business.legal.terms"), url: "https://www.termsfeed.com/live/38c9cb63-6bb5-49d8-a2e1-38f3e11dc297")
                            }
                            .card(padding: 0)
                        }

                        Color.clear.frame(height: 24)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .sheet(isPresented: $showEdit) {
                EditBusinessView()
            }
        }
    }

    private var divider: some View {
        Rectangle().fill(Theme.separator).frame(height: 1).padding(.leading, 56)
    }

    private func infoRow(icon: String, color: Color, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(color.opacity(0.14))
                    .frame(width: 30, height: 30)
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(color)
            }
            Text(label).font(.system(size: 15, weight: .medium)).foregroundColor(Theme.primaryText)
            Spacer()
            Text(value)
                .font(.system(size: 14))
                .foregroundColor(value == "None" ? Theme.mutedText : Theme.secondaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func valueOrNone(_ s: String) -> String {
        s.trimmingCharacters(in: .whitespaces).isEmpty ? "None" : s
    }

    private func legalRow(icon: String, color: Color, label: String, url: String) -> some View {
        Button {
            if let u = URL(string: url) { UIApplication.shared.open(u) }
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(color.opacity(0.14))
                        .frame(width: 30, height: 30)
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Theme.primaryText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.mutedText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

struct EditBusinessView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var contact: String = ""
    @State private var phone: String = ""
    @State private var email: String = ""
    @State private var address: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "business.edit.section.name")) {
                    TextField(String(localized: "business.edit.field.name"), text: $name)
                }
                Section(String(localized: "business.edit.section.contact")) {
                    TextField(String(localized: "business.edit.field.contact"), text: $contact)
                    TextField(String(localized: "business.info.phone"), text: $phone)
                        .keyboardType(.phonePad)
                    TextField(String(localized: "business.info.email"), text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField(String(localized: "business.info.address"), text: $address)
                }
            }
            .navigationTitle(String(localized: "business.edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(String(localized: "common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "common.save")) {
                        var b = store.business
                        b.name = name.isEmpty ? "User" : name
                        b.contact = contact
                        b.phone = phone
                        b.email = email
                        b.address = address
                        store.business = b
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.green)
                }
            }
            .onAppear {
                name = store.business.name
                contact = store.business.contact
                phone = store.business.phone
                email = store.business.email
                address = store.business.address
            }
        }
    }
}

struct ProUpsellView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private let perks: [(String, String)] = [
        ("infinity", "Unlimited invoices"),
        ("paintbrush.fill", "Custom branding"),
        ("square.and.arrow.down.fill", "PDF export"),
        ("chart.bar.fill", "Advanced analytics")
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ZStack {
                    Theme.greenGradient
                    VStack(spacing: 12) {
                        ZStack {
                            Circle().fill(Color.white.opacity(0.2)).frame(width: 92, height: 92)
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 42, weight: .bold))
                                .foregroundColor(.white)
                        }
                        Text("Unlock Pro")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("Everything you need to grow")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(.vertical, 36)
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.top, 12)

                VStack(spacing: 12) {
                    ForEach(perks, id: \.0) { perk in
                        HStack(spacing: 12) {
                            ZStack {
                                Circle().fill(Theme.greenSoft).frame(width: 36, height: 36)
                                Image(systemName: perk.0)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Theme.green)
                            }
                            Text(perk.1)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Theme.primaryText)
                            Spacer()
                            Image(systemName: "checkmark")
                                .foregroundColor(Theme.green)
                                .font(.system(size: 13, weight: .bold))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color.black.opacity(0.04), lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)

                Spacer()

                Button {
                    store.business.isPro = true
                    dismiss()
                } label: {
                    Text("Upgrade — $9.99 / month")
                }
                .buttonStyle(GreenPillButtonStyle())
                .padding(.horizontal, 24)

                Button("Maybe later") { dismiss() }
                    .foregroundColor(Theme.mutedText)
                    .padding(.top, 14)
                    .padding(.bottom, 12)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(Theme.primaryText)
                    }
                }
            }
        }
    }
}
