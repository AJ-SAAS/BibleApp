//
//  JourneyDetailView.swift
//  Bible for Moms
//
//  Opening a journey now shows the 30-day path (JourneyPathView.swift).
//  This file stays so every place that already opens JourneyDetailView
//  gets the new path without any other changes.
//

import SwiftUI

struct JourneyDetailView: View {
    let journey: Journey

    var body: some View {
        JourneyPathView(journey: journey)
    }
}
