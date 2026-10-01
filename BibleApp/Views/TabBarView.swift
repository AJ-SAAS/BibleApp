//
//  TabBarView.swift
//  Bible for Moms
//
//  Four tabs (Today, Journeys, Bible, Me) in a floating glass bar.
//  The bar shows on the four main screens and hides itself on any screen
//  opened from them, so it never covers a button.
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

/// Shows the bar only while one of the four main screens is on screen.
final class TabBarVisibility: ObservableObject {
    static let shared = TabBarVisibility()
    @Published var hidden = false
    private var visibleRoots = Set<AppTab>()

    func rootAppeared(_ tab: AppTab) {
        visibleRoots.insert(tab)
        update()
    }

    func rootDisappeared(_ tab: AppTab) {
        visibleRoots.remove(tab)
        // Wait a beat so switching tabs never flickers the bar
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { self.update() }
    }

    private func update() {
        let h = visibleRoots.isEmpty
        if h != hidden { hidden = h }
    }
}

private extension View {
    func tracksRoot(_ tab: AppTab) -> some View {
        self.onAppear { TabBarVisibility.shared.rootAppeared(tab) }
            .onDisappear { TabBarVisibility.shared.rootDisappeared(tab) }
    }
}

struct TabBarView: View {
    @EnvironmentObject var authState: AuthenticationState
    @State private var selected: AppTab = .today
    @ObservedObject private var barVisibility = TabBarVisibility.shared

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selected) {
                NavigationStack { TodayView(selectedTab: $selected).tracksRoot(.today) }
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: barVisibility.hidden ? 0 : 76) }
                    .tag(AppTab.today)
                    .toolbar(.hidden, for: .tabBar)

                NavigationStack { JourneyBrowseView().tracksRoot(.journeys) }
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: barVisibility.hidden ? 0 : 76) }
                    .tag(AppTab.journeys)
                    .toolbar(.hidden, for: .tabBar)

                NavigationStack { BibleView().tracksRoot(.bible) }
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: barVisibility.hidden ? 0 : 76) }
                    .tag(AppTab.bible)
                    .toolbar(.hidden, for: .tabBar)

                NavigationStack { MeView(selectedTab: $selected).tracksRoot(.me) }
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: barVisibility.hidden ? 0 : 76) }
                    .tag(AppTab.me)
                    .toolbar(.hidden, for: .tabBar)
            }
            .environmentObject(authState)
            .environmentObject(barVisibility)
            .tint(.mlClay)

            if !barVisibility.hidden {
                GlassTabBar(selected: $selected)
                    .padding(.horizontal, 22)
                    .padding(.bottom, 6)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: barVisibility.hidden)
    }
}

struct GlassTabBar: View {
    @Binding var selected: AppTab
    @Namespace private var pill
    private var dark: Bool { DayLight.now.isNight }

    var body: some View {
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
    }
}
