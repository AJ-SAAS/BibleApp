import SwiftUI
import RevenueCat
import Combine

@MainActor
final class PurchaseViewModel: ObservableObject {

    @Published var isPremium = false
    /// When she's in a free trial, the day it ends. nil otherwise.
    @Published private(set) var trialEndDate: Date?
    @Published var currentOffering: Offering?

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
    }
}
