//
//  MetaTracking.swift
//  Bible for Moms
//
//  Connects the app to Meta (Facebook) ads.
//  - Installs and app opens are logged by the Meta SDK on its own.
//  - "Saw the paywall" is logged here, so ads can learn who is interested.
//  - Trials, purchases and renewals are sent by RevenueCat's Meta
//    integration (server side), so they are counted once, even when
//    a trial turns paid while the app is closed.
//
//  Needs the FacebookCore package and these Info.plist keys:
//  FacebookAppID, FacebookClientToken, FacebookDisplayName.
//

import UIKit
import FacebookCore
import RevenueCat
import AppTrackingTransparency

enum MetaTracking {

    /// Call once at launch, right AFTER Purchases.configure(...).
    static func start() {
        ApplicationDelegate.shared.application(UIApplication.shared, didFinishLaunchingWithOptions: nil)

        // Lets RevenueCat match her trial and purchase to the Meta ad she came from.
        Purchases.shared.attribution.collectDeviceIdentifiers()
        Purchases.shared.attribution.setFBAnonymousID(AppEvents.shared.anonymousID)
    }

    /// She saw the paywall. Logged at most once per app launch.
    private static var paywallLogged = false
    static func paywallShown(from place: String) {
        guard !paywallLogged else { return }
        paywallLogged = true
        AppEvents.shared.logEvent(.initiatedCheckout, parameters: [AppEvents.ParameterName("source"): place])
    }


    /// Shows Apple's "Allow app to track?" pop-up once, a moment after Today appears.
    static func askToTrackOnce() async {
        guard ATTrackingManager.trackingAuthorizationStatus == .notDetermined else { return }
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        guard await UIApplication.shared.applicationState == .active else { return }
        _ = await ATTrackingManager.requestTrackingAuthorization()
        Purchases.shared.attribution.collectDeviceIdentifiers()
    }
}
