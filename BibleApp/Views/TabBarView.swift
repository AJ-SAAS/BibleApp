//
//  TabBarView.swift
//  Bible for Moms
//
//  Four tabs (Today, Journeys, Bible, Me) in a floating glass bar,
//  plus a glass heart button for "How are you, right now?".
//

import SwiftUI

enum AppTab: Int, CaseIterable {
    case today, journeys, bible, me

    var title: String {
        switch self {
        case .today: return "Today"
        case .journeys: return "Journeys"
        case .bible: return "Bible"
        case .me: return "Me"
        }
    }
    var icon: String {
        switch self {
        case .today: return "sun.max"
        case .journeys: return "map"
        case .bible: return "book"
        case .me: return "person"
        }
    }
}

/// Lets screens hide the floating bar (for example while reading).
final class TabBarVisibility: ObservableObject {
    static let shared = TabBarVisibility()
    @Published var hidden = false
}

struct TabBarView: View {
    @EnvironmentObject var authState: AuthenticationState
    @State private var selected: AppTab = .today
    @State private var showRightNow = false
    @ObservedObject private var barVisibility = TabBarVisibility.shared

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selected) {
                NavigationStack { TodayView(selectedTab: $selected) }
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: barVisibility.hidden ? 0 : 76) }
                    .tag(AppTab.today)
                    .toolbar(.hidden, for: .tabBar)

                NavigationStack { JourneyBrowseView() }
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: barVisibility.hidden ? 0 : 76) }
                    .tag(AppTab.journeys)
                    .toolbar(.hidden, for: .tabBar)

                NavigationStack { BibleView() }
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: barVisibility.hidden ? 0 : 76) }
                    .tag(AppTab.bible)
                    .toolbar(.hidden, for: .tabBar)

                NavigationStack { MeView(selectedTab: $selected) }
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: barVisibility.hidden ? 0 : 76) }
                    .tag(AppTab.me)
                    .toolbar(.hidden, for: .tabBar)
            }
            .environmentObject(authState)
            .environmentObject(barVisibility)

            if !barVisibility.hidden {
                GlassTabBar(selected: $selected) { showRightNow = true }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 6)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: barVisibility.hidden)
        .sheet(isPresented: $showRightNow) {
            RightNowView()
                .presentationDetents([.large])
                .presentationCornerRadius(34)
        }
    }
}

struct GlassTabBar: View {
    @Binding var selected: AppTab
    var onHeart: () -> Void
    @Namespace private var pill
    private var dark: Bool { DayLight.now.isNight }

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 2) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    let on = tab == selected
                    Button {
                        Haptics.select()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { selected = tab }
                    } label: {
                        VStack(spacing: 2) {
                            Image(systemName: on ? tab.icon + ".fill" : tab.icon)
                                .font(.system(size: 19, weight: on ? .semibold : .regular))
                                .symbolRenderingMode(.monochrome)
                            Text(tab.title)
                                .font(.system(size: 10, weight: on ? .semibold : .medium))
                        }
                        .foregroundColor(on ? (dark ? Color(hex: "#F0A882") : .mlClay) : (dark ? Color(hex: "#B8A396") : .mlInkSoft))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background {
                            if on {
                                Capsule()
                                    .fill((dark ? Color(hex: "#FFECDC").opacity(0.12) : Color.mlClay.opacity(0.10)))
                                    .matchedGeometryEffect(id: "pill", in: pill)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tab.title)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(5)
            .bfmGlass(Capsule(), dark: dark)

            Button {
                Haptics.tap()
                onHeart()
            } label: {
                Image(systemName: "heart")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundColor(dark ? Color(hex: "#F0A882") : .mlClay)
                    .frame(width: 62, height: 62)
                    .bfmGlass(Circle(), dark: dark)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("How are you, right now?")
        }
    }
}
