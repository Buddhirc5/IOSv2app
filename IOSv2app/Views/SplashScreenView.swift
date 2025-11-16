//
//  SplashScreenView.swift
//  IOSv2app
//
//  Minimalist yellow/white launch experience
//

import SwiftUI
import Foundation

struct SplashScreenView: View {
    @State private var scale: CGFloat = 0.6
    @State private var opacity: Double = 0.0
    @State private var rotation: Double = -10
    @State private var showTitle = false
    @State private var showSubtitle = false
    @State private var animateLines = false
    @State private var orbs: [Orb] = Orb.seed
    @State private var ripple = false
    
    var onComplete: () -> Void
    
    private let accent = Color(red: 0.99, green: 0.84, blue: 0.34)
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            backgroundLines
            animatedOrbs
            rippleCircle
            heroStack
        }
        .onAppear(perform: start)
    }
    private var backgroundLines: some View {
        GeometryReader { geo in
            ForEach(0..<8) { index in
                Capsule()
                    .fill(accent.opacity(0.18))
                    .frame(width: geo.size.width * 0.84, height: 1.4)
                    .offset(x: animateLines ? CGFloat(index % 2 == 0 ? 28 : -18) : 0)
                    .position(
                        x: geo.size.width / 2,
                        y: geo.size.height * (0.2 + CGFloat(index) * 0.08)
                    )
                    .animation(
                        .easeInOut(duration: 1.4)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.08),
                        value: animateLines
                    )
            }
        }
        .ignoresSafeArea()
    }
    
    private var animatedOrbs: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(orbs) { orb in
                    Circle()
                        .fill(LinearGradient(colors: orb.gradient,
                                             startPoint: .topLeading,
                                             endPoint: .bottomTrailing))
                        .frame(width: orb.size, height: orb.size)
                        .position(x: orb.position.x * geo.size.width,
                                  y: orb.position.y * geo.size.height)
                        .blur(radius: 18)
                        .opacity(0.55)
                        .offset(x: orb.phase ? orb.floatRange : -orb.floatRange,
                                y: orb.phase ? -orb.floatRange/2 : orb.floatRange/2)
                        .animation(.easeInOut(duration: orb.speed).repeatForever(autoreverses: true), value: orb.phase)
                }
            }
        }
        .allowsHitTesting(false)
    }
    
    private var rippleCircle: some View {
        Circle()
            .stroke(accent.opacity(0.25), lineWidth: 2)
            .frame(width: ripple ? 260 : 80, height: ripple ? 260 : 80)
            .scaleEffect(ripple ? 1.1 : 0.8)
            .opacity(ripple ? 0 : 1)
            .animation(.easeOut(duration: 2.4).repeatForever(autoreverses: false), value: ripple)
            .onAppear { ripple = true }
    }
    private var heroStack: some View {
        VStack(spacing: 28) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.32), accent.opacity(0.05)],
                            center: .center,
                            startRadius: 4,
                            endRadius: 120
                        )
                    )
                    .frame(width: 160, height: 160)
                    .blur(radius: 8)
                
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [accent.opacity(0.6), accent.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
                    .frame(width: 130, height: 130)
                    .opacity(0.7)
                
                Circle()
                    .fill(Color.white)
                    .frame(width: 120, height: 120)
                    .shadow(color: accent.opacity(0.25), radius: 18, y: 12)
                    .overlay(
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 58, weight: .thin))
                            .foregroundColor(accent)
                            .symbolEffect(.bounce, options: .repeat(3))
                    )
            }
            .scaleEffect(scale)
            .rotationEffect(.degrees(rotation))
            .opacity(opacity)
            
            VStack(spacing: 10) {
                if showTitle {
                    Text("WriterMood")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                        .transition(.scale.combined(with: .opacity))
                }
                
                if showSubtitle {
                    Text("Your emotional creative companion")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .transition(.opacity)
                }
            }
        }
    }
    private func start() {
        withAnimation(.spring(response: 0.9, dampingFraction: 0.7)) {
            scale = 1.0
            opacity = 1.0
            rotation = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            animateLines = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            orbs = orbs.map { $0.activating() }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                showTitle = true
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeInOut(duration: 0.6)) {
                showSubtitle = true
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            withAnimation(.easeOut(duration: 0.55)) {
                onComplete()
            }
        }
    }
}


private struct Orb: Identifiable {
    let id = UUID()
    let size: CGFloat
    let position: CGPoint
    let speed: Double
    let floatRange: CGFloat
    let gradient: [Color]
    var phase: Bool = false

    func activating() -> Orb {
        var copy = self
        copy.phase.toggle()
        return copy
    }

    static var seed: [Orb] = [
        Orb(size: 160, position: CGPoint(x: 0.2, y: 0.28), speed: 6.0, floatRange: 28, gradient: [Color(hex: "#FFF4B2"), Color(hex: "#FFD86F")]),
        Orb(size: 120, position: CGPoint(x: 0.8, y: 0.22), speed: 5.2, floatRange: 24, gradient: [Color(hex: "#FFE8A8"), Color(hex: "#FFD1AA")]),
        Orb(size: 110, position: CGPoint(x: 0.3, y: 0.62), speed: 4.8, floatRange: 22, gradient: [Color(hex: "#FFF4C2"), Color(hex: "#FFDEA2")]),
        Orb(size: 100, position: CGPoint(x: 0.75, y: 0.65), speed: 5.6, floatRange: 26, gradient: [Color(hex: "#FFF6B8"), Color(hex: "#FFCFA8")]),
        Orb(size: 90, position: CGPoint(x: 0.5, y: 0.4), speed: 6.5, floatRange: 20, gradient: [Color(hex: "#FFF7D6"), Color(hex: "#FFD7A8")])
    ]
}


private extension Color {
    init(hex: String) {
        var value = hex
        if value.hasPrefix("#") { value.removeFirst() }
        var int: UInt64 = 0
        Scanner(string: value).scanHexInt64(&int)
        let r, g, b: UInt64
        switch value.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (255, 255, 255)
        }
        self.init(.sRGB,
                  red: Double(r) / 255.0,
                  green: Double(g) / 255.0,
                  blue: Double(b) / 255.0,
                  opacity: 1.0)
    }
}
