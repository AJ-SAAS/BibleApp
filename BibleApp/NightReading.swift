//
//  NightReading.swift
//  Bible for Moms
//
//  Night mode for the screens she reads closely (Journeys and Bible).
//  From 8pm to 5am (the same hours Today goes dark) these screens switch
//  to warm brown with soft cream text, so a bright page never hurts her eyes.
//
//  How it works: the app's colors (.mlCream, .mlInk and the rest) each have a
//  day and a night version. A screen shows the night version only when it is
//  wrapped in .nightReading(). Every other screen stays exactly as it was.
//

import SwiftUI
import UIKit

// MARK: - Turning it on for a screen

extension DayLight {
    /// The painted scene to use on reading screens: night after dark, dawn otherwise.
    static var reading: DayLight { DayLight.now.isNight ? .night : .dawn }
}

extension View {
    /// Night colors after dark, day colors otherwise.
    func nightReading() -> some View {
        environment(\.colorScheme, DayLight.now.isNight ? .dark : .light)
    }

    /// Always day colors (for screens like the paywall that should never go dark).
    func dayOnly() -> some View {
        environment(\.colorScheme, .light)
    }

    /// The frosted glass look, in the right version for day or night.
    func autoGlass<S: InsettableShape>(_ shape: S) -> some View {
        modifier(AutoGlass(shape: shape))
    }
}

private struct AutoGlass<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.colorScheme) private var scheme
    func body(content: Content) -> some View {
        content.bfmGlass(shape, dark: scheme == .dark)
    }
}

// MARK: - Colors with a day and a night version

extension Color {
    /// A color with a day version and a night version.
    static func dn(_ day: String, _ night: String) -> Color {
        let d = UIColor(bfmHex: day), n = UIColor(bfmHex: night)
        return Color(UIColor { $0.userInterfaceStyle == .dark ? n : d })
    }

    /// Cream text for use on fixed clay or gold shapes (never changes).
    static let mlOnClay = Color(hex: "#FFFBF5")
}

extension UIColor {
    convenience init(bfmHex: String) {
        let s = bfmHex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(red: CGFloat((v >> 16) & 0xFF) / 255,
                  green: CGFloat((v >> 8) & 0xFF) / 255,
                  blue: CGFloat(v & 0xFF) / 255,
                  alpha: 1)
    }
}
