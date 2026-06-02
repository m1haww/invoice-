import SwiftUI
import RevenueCatUI

struct ContentView: View {
    @StateObject private var store = AppStore()

    var body: some View {
        Group {
            if store.hasSeenOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .environmentObject(store)
        .onAppear {
            store.checkSubscriptionStatus()
        }
        .fullScreenCover(isPresented: $store.showPaywall) {
            if store.hasExpiredTrial {
                SubscriptionView()
                    .environmentObject(store)
            } else {
                PaywallView()
                    .onPurchaseCompleted { customerInfo in
                        store.checkSubscriptionStatus()
                        if store.business.isPro { store.showPaywall = false }
                    }
                    .onRestoreCompleted { customerInfo in
                        store.checkSubscriptionStatus()
                        if store.business.isPro { store.showPaywall = false }
                    }
            }
        }
    }
}
