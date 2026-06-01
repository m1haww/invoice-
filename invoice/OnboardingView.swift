import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var store: AppStore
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
            title: "Create Professional Invoices",
            subtitle: "Build beautiful invoices in seconds with our easy-to-use invoice maker designed for small businesses.",
            tint: Theme.green,
            bg: Theme.greenSoft
        ),
        Slide(
            image: "onboarding2",
            title: "Manage Your Clients",
            subtitle: "Keep track of all your clients and their contact information in one organized place.",
            tint: Theme.accent,
            bg: Color(red: 0.88, green: 0.93, blue: 1.0)
        ),
        Slide(
            image: "onboarding3",
            title: "Track Your Business",
            subtitle: "Monitor your revenue, track payments, and grow your business with detailed insights.",
            tint: Theme.greenDark,
            bg: Theme.greenTint
        )
    ]

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(slides.indices, id: \.self) { i in
                        slideView(slides[i])
                            .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: page)

                pageIndicator
                    .padding(.bottom, 22)

                Button(action: advance) {
                    HStack(spacing: 8) {
                        Text(page == slides.count - 1 ? "Get Started" : "Next")
                        Image(systemName: page == slides.count - 1 ? "checkmark" : "arrow.right")
                            .font(.system(size: 14, weight: .bold))
                    }
                }
                .buttonStyle(GreenPillButtonStyle())
                .padding(.horizontal, 24)

                Button("Skip") {
                    finish()
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Theme.mutedText)
                .padding(.top, 16)
                .padding(.bottom, 8)
                .opacity(page == slides.count - 1 ? 0 : 1)
                .disabled(page == slides.count - 1)
            }
            .padding(.bottom, 20)
        }
    }

    private func slideView(_ slide: Slide) -> some View {
        VStack(spacing: 28) {
            Spacer()
            Image(slide.image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(maxHeight: 320)
                .padding(.horizontal, 24)
            VStack(spacing: 14) {
                Text(slide.title)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.primaryText)
                    .multilineTextAlignment(.center)
                Text(slide.subtitle)
                    .font(.system(size: 15))
                    .foregroundColor(Theme.secondaryText)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 36)
            }
            Spacer()
            Spacer()
        }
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
    }
}

#Preview {
    OnboardingView().environmentObject(AppStore())
}
