import SwiftUI
import RevenueCat
import Combine
import StoreKit

@MainActor
final class PurchaseViewModel: ObservableObject {

    @Published var isPremium = false
    /// When she's in a free trial, the day it ends. nil otherwise.
    @Published private(set) var trialEndDate: Date?
    @Published var currentOffering: Offering?
    /// "Weekly", "Yearly" or "Premium" while she has access. nil on the free plan.
    @Published private(set) var planName: String?
    /// When her plan renews (or ends, if she turned off auto-renew).
    @Published private(set) var renewalDate: Date?
    @Published private(set) var willRenew = true

    @Published var isLoading = false
    @Published var errorMessage: String?

    /// Product IDs this person can still get a free trial on.
    /// (Apple allows one intro offer per subscription group per person.)
    @Published private(set) var trialEligibleProductIDs: Set<String> = []

    private let subscriptionService = SubscriptionService.shared
    private var observationTask: Task<Void, Never>?

    init() {
        observeCustomerInfo()

        Task {
            await loadOfferings()
            await refreshPremiumStatus()
        }
    }

    deinit {
        observationTask?.cancel()
    }

    // MARK: - Packages

    var weeklyPackage: Package? { currentOffering?.weekly }
    var monthlyPackage: Package? { currentOffering?.monthly }
    var annualPackage: Package? { currentOffering?.annual }

    // MARK: - Trials

    func isTrialEligible(_ package: Package) -> Bool {
        trialEligibleProductIDs.contains(package.storeProduct.productIdentifier)
    }

    /// Number of free days she gets on this package, or nil if no trial for her.
    func trialDays(for package: Package?) -> Int? {
        guard let package,
              isTrialEligible(package),
              let discount = package.storeProduct.introductoryDiscount,
              discount.paymentMode == .freeTrial else { return nil }
        let p = discount.subscriptionPeriod
        switch p.unit {
        case .day: return p.value
        case .week: return p.value * 7
        case .month: return p.value * 30
        case .year: return p.value * 365
        @unknown default: return nil
        }
    }

    /// e.g. "7 days" if she can get a free trial on this package, otherwise nil.
    func trialLength(for package: Package) -> String? {
        guard let days = trialDays(for: package) else { return nil }
        return days == 1 ? "1 day" : "\(days) days"
    }

    // MARK: - What's free

    /// Free: the whole Bible, Right Now, today's verse, and Day 1 of any journey.
    /// Premium: every journey day after that.
    static let freeJourneyDays = 1

    func canOpen(dayNumber: Int) -> Bool {
        isPremium || dayNumber <= Self.freeJourneyDays
    }

    var hasAnyTrial: Bool {
        trialDays(for: annualPackage) != nil || trialDays(for: weeklyPackage) != nil
    }

    /// The trial length to celebrate on the gift screen (yearly first). Defaults to 7.
    /// Days left in an active free trial (rounded up), or nil.
    var activeTrialDaysLeft: Int? {
        guard let end = trialEndDate else { return nil }
        let days = Int(ceil(end.timeIntervalSinceNow / 86_400))
        return days > 0 ? days : nil
    }

    var headlineTrialDays: Int {
        trialDays(for: annualPackage) ?? trialDays(for: weeklyPackage) ?? 7
    }

    private func checkTrialEligibility() async {
        guard let packages = currentOffering?.availablePackages else { return }
        var eligible: Set<String> = []
        for package in packages where package.storeProduct.introductoryDiscount?.paymentMode == .freeTrial {
            let status = await Purchases.shared.checkTrialOrIntroDiscountEligibility(product: package.storeProduct)
            if status == .eligible {
                eligible.insert(package.storeProduct.productIdentifier)
            }
        }
        trialEligibleProductIDs = eligible
    }

    // MARK: - Load Products

    func loadOfferings() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let offerings = try await subscriptionService.getOfferings()
            currentOffering = offerings.current
            await checkTrialEligibility()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Purchase

    /// Returns true if the purchase went through.
    @discardableResult
    func purchase(_ package: Package) async -> Bool {
        isLoading = true
        defer { isLoading = false }

        do {
            let customerInfo = try await subscriptionService.purchase(package: package)
            updatePremiumStatus(customerInfo)
            return isPremium
        } catch let error as ErrorCode {
            if error != .purchaseCancelledError {
                errorMessage = error.localizedDescription
            }
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Restore

    func restorePurchases() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let customerInfo = try await subscriptionService.restorePurchases()
            updatePremiumStatus(customerInfo)
            if !isPremium {
                errorMessage = "We couldn't find an active plan for this Apple ID."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Refresh Status

    func refreshPremiumStatus() async {
        do {
            let customerInfo = try await subscriptionService.customerInfo()
            updatePremiumStatus(customerInfo)
        } catch {
            print(error.localizedDescription)
        }
    }

    // MARK: - Observe RevenueCat

    private func observeCustomerInfo() {
        observationTask = Task { [weak self] in
            for await customerInfo in Purchases.shared.customerInfoStream {
                guard let self else { return }
                self.updatePremiumStatus(customerInfo)
            }
        }
    }

    // MARK: - Premium Status

    private func updatePremiumStatus(_ customerInfo: CustomerInfo) {
        let entitlement = customerInfo.entitlements.active[Constants.premiumEntitlement]
        isPremium = entitlement != nil
        trialEndDate = entitlement?.periodType == .trial ? entitlement?.expirationDate : nil
        if let entitlement {
            let id = entitlement.productIdentifier.lowercased()
            planName = id.contains("week") ? "Weekly" : ((id.contains("year") || id.contains("annual")) ? "Yearly" : "Premium")
            renewalDate = entitlement.expirationDate
            willRenew = entitlement.willRenew
        } else {
            planName = nil
            renewalDate = nil
            willRenew = true
        }
    }
}

// MARK: - Subscription card (Me tab and Settings)


/// Shows "Premium member" or "Free plan". Reads the same PurchaseViewModel
/// the paywall uses, so it can never disagree with what she actually has.
struct SubscriptionCard: View {
    @EnvironmentObject private var purchases: PurchaseViewModel
    @Environment(\.openURL) private var openURL
    @State private var showPaywall = false
    @State private var restoring = false

    private func short(_ date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day())
    }

    private var premiumLine: String {
        if let days = purchases.activeTrialDaysLeft, let end = purchases.trialEndDate {
            return "Free trial · \(days) day\(days == 1 ? "" : "s") left (ends \(short(end)))"
        }
        let plan = purchases.planName ?? "Premium"
        guard let date = purchases.renewalDate else { return "\(plan) plan · active" }
        return purchases.willRenew ? "\(plan) plan · renews \(short(date))" : "\(plan) plan · ends \(short(date))"
    }

    var body: some View {
        Group {
            if purchases.isPremium { premium } else { free }
        }
        .task { await purchases.refreshPremiumStatus() }
        .sheet(isPresented: $showPaywall) {
            PaywallView(onCompletion: { _ in showPaywall = false }, onClose: { showPaywall = false })
                .environmentObject(purchases)
        }
    }

    // MARK: Premium

    private var premium: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 14))
                Text("PREMIUM MEMBER")
                    .font(.system(size: 11.5, weight: .bold))
                    .tracking(1.6)
            }
            .foregroundColor(Color(hex: "#FBE3CF"))
            Text("You have full access")
                .font(.mlSerif(24))
                .foregroundColor(.mlPaper)
                .padding(.top, 6)
            Text(premiumLine)
                .font(.system(size: 14))
                .foregroundColor(Color.mlPaper.opacity(0.8))
                .padding(.top, 3)
            Text("Every journey, the full path, and every keepsake are yours. Thank you for being here.")
                .font(.system(size: 13.5))
                .foregroundColor(Color.mlPaper.opacity(0.75))
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            Button {
                manage()
            } label: {
                Text("Manage subscription")
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(.mlClayDeep)
                    .padding(.horizontal, 18)
                    .frame(height: 42)
                    .background(Capsule().fill(Color.mlPaper))
            }
            .buttonStyle(.plain)
            .padding(.top, 16)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "#B9644A"), .mlClayDeep], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 90))
                        .foregroundColor(Color.white.opacity(0.08))
                        .offset(x: 18, y: -18)
                }
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .shadow(color: Color.mlClay.opacity(0.25), radius: 16, y: 10)
        )
        .accessibilityElement(children: .combine)
    }

    // MARK: Free

    private var free: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("FREE PLAN")
                .font(.system(size: 11.5, weight: .bold))
                .tracking(1.6)
                .foregroundColor(.mlClay)
            Text("Subscribe for all access")
                .font(.mlSerif(24))
                .foregroundColor(.mlInk)
                .padding(.top, 6)
            Text("All journeys, the full 30-day path, and every keepsake.")
                .font(.system(size: 14))
                .foregroundColor(.mlInkSoft)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            HStack(spacing: 14) {
                Button {
                    Haptics.tap()
                    showPaywall = true
                } label: {
                    Text("See plans")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.mlPaper)
                        .padding(.horizontal, 22)
                        .frame(height: 44)
                        .background(Capsule().fill(Color.mlClay))
                }
                .buttonStyle(.plain)
                Button {
                    restoring = true
                    Task {
                        await purchases.restorePurchases()
                        restoring = false
                    }
                } label: {
                    Text(restoring ? "Checking…" : "Restore purchases")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.mlInkSoft)
                }
                .buttonStyle(.plain)
                .disabled(restoring)
            }
            .padding(.top, 16)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.mlPaper))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(Color(hex: "#EFE4D6")))
    }

    private func manage() {
        Haptics.tap()
        if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            Task {
                do { try await StoreKit.AppStore.showManageSubscriptions(in: scene) }
                catch { if let url = URL(string: "https://apps.apple.com/account/subscriptions") { openURL(url) } }
            }
        } else if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            openURL(url)
        }
    }
}
