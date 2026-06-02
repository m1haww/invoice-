import SwiftUI
import StoreKit

struct OnboardingView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.requestReview) private var requestReview
    @State private var page: Int = 0

    private struct Slide {
        let image: String
        let title: String
        let subtitle: String
        let tint: Color
        let bg: Color
    }

    private let slides: [Slide] = [
        Slide(
            image: "onboarding1",
            title: String(localized: "onboarding.slide1.title"),
            subtitle: String(localized: "onboarding.slide1.subtitle"),
            tint: Theme.green,
            bg: Theme.greenSoft
        ),
        Slide(
            image: "onboarding2",
            title: String(localized: "onboarding.slide2.title"),
            subtitle: String(localized: "onboarding.slide2.subtitle"),
            tint: Theme.accent,
            bg: Color(red: 0.88, green: 0.93, blue: 1.0)
        ),
        Slide(
            image: "onboarding3",
            title: String(localized: "onboarding.slide3.title"),
            subtitle: String(localized: "onboarding.slide3.subtitle"),
            tint: Theme.greenDark,
            bg: Theme.greenTint
        )
    ]

    private let screenHeight = UIScreen.main.bounds.height
    private let screenWidth  = UIScreen.main.bounds.width

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white

            // Full-bleed image layer — sized using real screen bounds so it
            // covers the status bar regardless of safe area insets
            TabView(selection: $page) {
                ForEach(slides.indices, id: \.self) { i in
                    Image(slides[i].image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: screenWidth, height: screenHeight * 0.58)
                        .clipped()
                        .tag(i)
                        .padding(.top, -screenHeight * 0.1)
                        .overlay(
                            VStack {
                                Spacer()
                                
                                LinearGradient(
                                    stops: [
                                        .init(color: .clear, location: 0.30),
                                        .init(color: .white.opacity(0.5), location: 0.60),
                                        .init(color: .white, location: 0.82)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .frame(width: screenWidth, height: screenHeight * 0.2)
                                .allowsHitTesting(false)
                            }
                        )
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(width: screenWidth, height: screenHeight * 0.58)
            .frame(maxHeight: .infinity, alignment: .top)

            // Bottom content panel
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    Text(slides[page].title)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.primaryText)
                        .multilineTextAlignment(.center)
                        .animation(.easeInOut(duration: 0.25), value: page)

                    Text(slides[page].subtitle)
                        .font(.system(size: 15))
                        .foregroundColor(Theme.secondaryText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 36)
                        .animation(.easeInOut(duration: 0.25), value: page)
                }
                .padding(.vertical, 28)
                .padding(.horizontal, 8)

                pageIndicator
                    .padding(.top, 24)
                    .padding(.bottom, 22)

                Button(action: advance) {
                    HStack(spacing: 8) {
                        Text(page == slides.count - 1 ? String(localized: "onboarding.button.getstarted") : String(localized: "onboarding.button.next"))
                        Image(systemName: page == slides.count - 1 ? "checkmark" : "arrow.right")
                            .font(.system(size: 14, weight: .bold))
                    }
                }
                .buttonStyle(GreenPillButtonStyle())
                .padding(.horizontal, 24)

                Button(String(localized: "onboarding.button.skip")) {
                    finish()
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Theme.mutedText)
                .padding(.top, 16)
                .padding(.bottom, 8)
                .opacity(page == slides.count - 1 ? 0 : 1)
                .disabled(page == slides.count - 1)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
        }
        .ignoresSafeArea(edges: .top)
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(slides.indices, id: \.self) { i in
                Capsule()
                    .fill(i == page ? Theme.green : Color(white: 0.86))
                    .frame(width: i == page ? 22 : 7, height: 7)
                    .animation(.spring(response: 0.35, dampingFraction: 0.8), value: page)
            }
        }
    }

    private func advance() {
        if page < slides.count - 1 {
            withAnimation { page += 1 }
        } else {
            finish()
        }
    }

    private func finish() {
        store.hasSeenOnboarding = true
        requestReview()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            store.showPaywall = true
        }
    }
}
