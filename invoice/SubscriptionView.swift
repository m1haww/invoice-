import SwiftUI
import RevenueCat

struct SubscriptionView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    // MARK: - State
    @State private var packages: [Package] = []
    @State private var selectedPackage: Package? = nil
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var errorMessage: String? = nil
    @State private var showError = false

    // MARK: - Package IDs
    private let trialID  = "com.invoicer.weekly.3.days.trial"
    private let weeklyID = "com.invoicer.weekly"
    private let entitlementID = "U0035 Invoicer Pro"

    // MARK: - Feature rows
    private var features: [(icon: String, emoji: String, title: String, subtitle: String)] {
        [
            ("doc.text.fill",          "🗒️", String(localized: "subscription.feature.invoices.title"),   String(localized: "subscription.feature.invoices.subtitle")),
            ("dollarsign.circle.fill", "💱", String(localized: "subscription.feature.currencies.title"), String(localized: "subscription.feature.currencies.subtitle")),
            ("paintbrush.fill",        "🎨", String(localized: "subscription.feature.templates.title"),  String(localized: "subscription.feature.templates.subtitle")),
            ("checkmark.seal.fill",    "✅", String(localized: "subscription.feature.tracking.title"),   String(localized: "subscription.feature.tracking.subtitle")),
        ]
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.96, blue: 0.98).ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                topBar

                // Scrollable content — hero + features only
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        heroSection

                        featureCard
                            .padding(.top, 20)
                            .padding(.horizontal, 16)

                        // Extra bottom space so content isn't hidden behind the footer
                        Color.clear.frame(height: 24)
                    }
                }

                // Pinned bottom panel — always visible
                VStack(spacing: 0) {
                    // Subtle top separator
                    Rectangle()
                        .fill(Color.black.opacity(0.06))
                        .frame(height: 1)

                    VStack(spacing: 10) {
                        planSection
                            .padding(.horizontal, 16)
                            .padding(.top, 16)

                        ctaButton
                            .padding(.horizontal, 24)
                            .padding(.top, 4)

                        footerLinks
                            .padding(.top, 8)
                            .padding(.bottom, 12)
                    }
                }
                .background(Color(red: 0.95, green: 0.96, blue: 0.98))
            }
        }
        .alert(String(localized: "subscription.error.title"), isPresented: $showError, presenting: errorMessage) { _ in
            Button(String(localized: "common.ok"), role: .cancel) {}
        } message: { msg in
            Text(msg)
        }
        .onAppear { loadPackages() }
    }

    // MARK: - Top bar
    private var topBar: some View {
        HStack {
            Button {
                restorePurchases()
            } label: {
                Text(String(localized: "subscription.button.restore"))
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Theme.accent)
            }
            .padding(.leading, 20)
            .disabled(isRestoring)

            Spacer()

            Button {
                dismiss()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color(white: 0.88))
                        .frame(width: 30, height: 30)
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color(white: 0.45))
                }
            }
            .padding(.trailing, 20)
        }
        .padding(.top, 6)
        .padding(.bottom, 8)
    }

    // MARK: - Hero
    private var heroSection: some View {
        VStack(spacing: 12) {
            // App icon-style crown badge
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.35, green: 0.60, blue: 1.0),
                                     Color(red: 0.18, green: 0.40, blue: 0.90)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 66, height: 66)
                    .shadow(color: Color(red: 0.18, green: 0.40, blue: 0.90).opacity(0.4),
                            radius: 16, x: 0, y: 8)

                Text("👑")
                    .font(.system(size: 36))
            }

            Text(String(localized: "subscription.hero.title"))
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(Theme.primaryText)

            Text(String(localized: "subscription.hero.subtitle"))
                .font(.system(size: 14))
                .foregroundColor(Theme.secondaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Feature card
    private var featureCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(features.enumerated()), id: \.offset) { idx, feature in
                HStack(spacing: 14) {
                    Text(feature.emoji)
                        .font(.system(size: 22))
                        .frame(width: 36, height: 36)
                        .background(Color(white: 0.95))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(feature.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.primaryText)
                        Text(feature.subtitle)
                            .font(.system(size: 12))
                            .foregroundColor(Theme.secondaryText)
                    }

                    Spacer()

                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Theme.accent)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)

                if idx < features.count - 1 {
                    Rectangle()
                        .fill(Theme.separator)
                        .frame(height: 1)
                        .padding(.leading, 66)
                }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
    }

    // MARK: - Plan selector
    private var planSection: some View {
        VStack(spacing: 10) {
            if packages.isEmpty {
                // Skeleton placeholders while loading
                ForEach(0..<2, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(white: 0.93))
                        .frame(height: 76)
                }
            } else {
                ForEach(packages, id: \.identifier) { pkg in
                    planRow(pkg)
                        .onTapGesture { selectedPackage = pkg }
                }
            }
        }
    }

    private func isTrial(_ pkg: Package) -> Bool {
        pkg.identifier == trialID ||
        pkg.storeProduct.introductoryDiscount?.paymentMode == .freeTrial
    }

    private func planRow(_ pkg: Package) -> some View {
        let trial      = isTrial(pkg)
        let isSelected = selectedPackage?.identifier == pkg.identifier

        let title    = trial ? String(localized: "subscription.plan.trial.title") : String(localized: "subscription.plan.weekly.title")
        let subtitle = trial
            ? String(format: String(localized: "subscription.plan.trial.subtitle"), pkg.localizedPriceString)
            : String(localized: "subscription.plan.weekly.subtitle")
        let price    = pkg.localizedPriceString
        let period   = String(localized: "subscription.plan.period")

        return ZStack(alignment: .topLeading) {
            // Card
            HStack(spacing: 12) {
                // Radio
                ZStack {
                    Circle()
                        .stroke(isSelected ? Theme.accent : Color(white: 0.82), lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle()
                            .fill(Theme.accent)
                            .frame(width: 12, height: 12)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Theme.primaryText)

                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(Theme.mutedText)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 1) {
                    Text(price)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                    Text(period)
                        .font(.system(size: 11))
                        .foregroundColor(Theme.mutedText)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                isSelected
                    ? Color(red: 0.91, green: 0.95, blue: 1.0)
                    : Color.white
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        isSelected ? Theme.accent : Color(white: 0.88),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .shadow(color: .black.opacity(isSelected ? 0.07 : 0.03), radius: 8, x: 0, y: 3)

            // "MOST POPULAR" badge on trial row
            if trial {
                Text(String(localized: "subscription.plan.popular"))
                    .font(.system(size: 9, weight: .heavy))
                    .tracking(0.6)
                    .foregroundColor(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Theme.accent)
                    .clipShape(Capsule())
                    .offset(x: 16, y: -10)
            }
        }
        .padding(.top, trial ? 10 : 0)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }

    // MARK: - CTA button
    private var ctaButton: some View {
        let label = selectedPackage.map { isTrial($0) ? String(localized: "subscription.button.trial") : String(localized: "subscription.button.subscribe") } ?? String(localized: "subscription.button.subscribe")

        return Button {
            purchase()
        } label: {
            HStack(spacing: 10) {
                if isPurchasing {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.85)
                } else {
                    Text(label)
                        .font(.system(size: 17, weight: .semibold))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                isPurchasing || selectedPackage == nil
                    ? AnyShapeStyle(Color(white: 0.78))
                    : AnyShapeStyle(Theme.greenGradient)
            )
            .clipShape(Capsule())
            .shadow(color: Theme.accent.opacity(isPurchasing ? 0 : 0.35), radius: 14, x: 0, y: 8)
            .scaleEffect(isPurchasing ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: isPurchasing)
        }
        .disabled(isPurchasing || isRestoring || selectedPackage == nil)
    }

    // MARK: - Footer
    private var footerLinks: some View {
        HStack(spacing: 16) {
            footerLink(String(localized: "subscription.footer.terms")) {
                UIApplication.shared.open(URL(string: "https://www.termsfeed.com/live/38c9cb63-6bb5-49d8-a2e1-38f3e11dc297")!)
            }
            Text("·").foregroundColor(Theme.mutedText).font(.system(size: 11))
            footerLink(String(localized: "subscription.footer.restore")) { restorePurchases() }
            Text("·").foregroundColor(Theme.mutedText).font(.system(size: 11))
            footerLink(String(localized: "subscription.footer.privacy")) {
                UIApplication.shared.open(URL(string: "https://www.termsfeed.com/live/38c9cb63-6bb5-49d8-a2e1-38f3e11dc297")!)
            }
        }
    }

    private func footerLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(Theme.secondaryText)
                .underline()
        }
        .buttonStyle(.plain)
    }

    // MARK: - RevenueCat logic

    private func loadPackages() {
        Purchases.shared.getOfferings { offerings, error in
            guard let offerings else { return }

            // Search all offerings for the two package IDs
            let allPackages = offerings.all.values.flatMap { $0.availablePackages }
            let ids = [trialID, weeklyID]
            let found = ids.compactMap { id in
                allPackages.first { $0.identifier == id }
            }

            // Fallback: if custom IDs not found, use current offering packages
            let raw = found.isEmpty
                ? (offerings.current?.availablePackages ?? [])
                : found

            // Always sort: trial first, weekly second
            let result = raw.sorted { a, _ in self.isTrial(a) }

            DispatchQueue.main.async {
                self.packages = result
                self.selectedPackage = result.first { self.isTrial($0) } ?? result.first
            }
        }
    }

    private func purchase() {
        guard let pkg = selectedPackage else { return }
        isPurchasing = true
        Purchases.shared.purchase(package: pkg) { transaction, customerInfo, error, userCancelled in
            DispatchQueue.main.async {
                isPurchasing = false
                if userCancelled { return }
                if let error {
                    errorMessage = error.localizedDescription
                    showError = true
                    return
                }
                let isPro = customerInfo?.entitlements[entitlementID]?.isActive == true
                store.business.isPro = isPro
                if isPro { dismiss() }
            }
        }
    }

    private func restorePurchases() {
        isRestoring = true
        Purchases.shared.restorePurchases { customerInfo, error in
            DispatchQueue.main.async {
                isRestoring = false
                if let error {
                    errorMessage = error.localizedDescription
                    showError = true
                    return
                }
                let isPro = customerInfo?.entitlements[entitlementID]?.isActive == true
                store.business.isPro = isPro
                if isPro { dismiss() }
            }
        }
    }
}
