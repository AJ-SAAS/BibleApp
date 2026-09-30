//
//  LaunchSplashView.swift
//  Bible for Moms
//
//  Shown every time the app opens: app icon in the center,
//  "Bible for Moms" underneath, a soft warm glow.
//

import SwiftUI

struct LaunchSplashView: View {
    @State private var shown = false

    var body: some View {
        ZStack {
            MorningBackground()

            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [Color(hex: "#FFE8C8").opacity(0.9), Color(hex: "#FFE8C8").opacity(0)],
                                             center: .center, startRadius: 0, endRadius: 120))
                        .frame(width: 240, height: 240)
                        .scaleEffect(shown ? 1 : 0.7)
                        .opacity(shown ? 1 : 0)

                    Image("Bibleformomslogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 112, height: 112)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .shadow(color: Color.mlClay.opacity(0.22), radius: 18, y: 12)
                        .scaleEffect(shown ? 1 : 0.92)
                        .opacity(shown ? 1 : 0)
                }
                .frame(height: 240)
                .padding(.top, -60)

                Text("Bible for Moms")
                    .font(.mlSerif(27))
                    .foregroundColor(.mlInk)
                    .opacity(shown ? 1 : 0)
                    .offset(y: shown ? 0 : 8)
                    .padding(.top, -62)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { shown = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Bible for Moms")
    }
}

#Preview {
    LaunchSplashView()
}
