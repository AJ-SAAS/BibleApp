import SwiftUI

// MARK: - ContentView (the ONE place that decides what screen shows)
//
// Every launch starts with the app icon splash.
// New user:       Splash → Welcome sunrise → onboarding → paywall → Home
// Returning user: Splash → "Did You Know" verse (tap to skip) → Home

struct ContentView: View {
    @EnvironmentObject var authState: AuthenticationState
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var showSplash = true
    @State private var showLaunchFact = true

    var body: some View {
        ZStack {
            if showSplash {
                LaunchSplashView()
                    .transition(.opacity)
            } else if !hasCompletedOnboarding {
                OnboardingFlowView(onFinish: finishOnboarding)
                    .transition(.opacity)
            } else if showLaunchFact {
                LaunchFactView {
                    withAnimation(.easeOut(duration: 0.4)) { showLaunchFact = false }
                }
                .transition(.opacity)
            } else {
                TabBarView()
                    .transition(.opacity)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            withAnimation(.easeInOut(duration: 0.5)) { showSplash = false }
        }
    }

    private func finishOnboarding() {
        if !authState.isAuthenticated {
            authState.updateAuthenticationState(isAuthenticated: false, isGuest: true)
        }
        // She just finished onboarding, so skip the "Did You Know" screen this time.
        showLaunchFact = false
        withAnimation(.easeOut(duration: 0.4)) {
            hasCompletedOnboarding = true
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthenticationState())
        .environmentObject(PurchaseViewModel())
}
