//
//  CustomModifiers.swift
//  IOSv2app
//
//  Custom SwiftUI modifiers and components
//

import SwiftUI

// MARK: - Shake Modifier

/// A modifier that adds a shake animation to a view
struct ShakeModifier: ViewModifier {
    @Binding var shake: Bool
    var intensity: CGFloat = 10
    
    func body(content: Content) -> some View {
        content
            .offset(x: shake ? intensity : 0)
            .animation(.easeInOut(duration: 0.1).repeatCount(shake ? 3 : 0, autoreverses: true), value: shake)
    }
}

extension View {
    /// Apply a shake animation to the view
    func shake(_ shake: Binding<Bool>, intensity: CGFloat = 10) -> some View {
        modifier(ShakeModifier(shake: shake, intensity: intensity))
    }
}

// MARK: - Pulse Animation Modifier

/// A modifier that adds a pulse animation to a view
struct PulseModifier: ViewModifier {
    @State private var isPulsing = false
    var scale: CGFloat = 1.1
    var duration: Double = 1.0
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? scale : 1.0)
            .opacity(isPulsing ? 0.8 : 1.0)
            .onAppear {
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
    }
}

extension View {
    /// Apply a pulse animation to the view
    func pulse(scale: CGFloat = 1.1, duration: Double = 1.0) -> some View {
        modifier(PulseModifier(scale: scale, duration: duration))
    }
}

// MARK: - Glow Modifier

/// A modifier that adds a glow effect to a view
struct GlowModifier: ViewModifier {
    var color: Color
    var radius: CGFloat = 10
    var intensity: Double = 0.5
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(intensity), radius: radius)
            .shadow(color: color.opacity(intensity * 0.5), radius: radius * 2)
    }
}

extension View {
    /// Apply a glow effect to the view
    func glow(color: Color, radius: CGFloat = 10, intensity: Double = 0.5) -> some View {
        modifier(GlowModifier(color: color, radius: radius, intensity: intensity))
    }
}

// MARK: - Bounce Modifier

/// A modifier that adds a bounce animation to a view
struct BounceModifier: ViewModifier {
    @Binding var bounce: Bool
    var intensity: CGFloat = 0.2
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(bounce ? 1.0 + intensity : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: bounce)
    }
}

extension View {
    /// Apply a bounce animation to the view
    func bounce(_ bounce: Binding<Bool>, intensity: CGFloat = 0.2) -> some View {
        modifier(BounceModifier(bounce: bounce, intensity: intensity))
    }
}

// MARK: - Accessibility Modifier

/// A modifier that enhances accessibility with proper labels and hints
struct AccessibilityModifier: ViewModifier {
    var label: String
    var hint: String? = nil
    var value: String? = nil
    var traits: AccessibilityTraits = []
    
    func body(content: Content) -> some View {
        content
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
            .accessibilityValue(value ?? "")
            .accessibilityAddTraits(traits)
    }
}

extension View {
    /// Enhance accessibility with proper labels and hints
    func accessibility(label: String, hint: String? = nil, value: String? = nil, traits: AccessibilityTraits = []) -> some View {
        modifier(AccessibilityModifier(label: label, hint: hint, value: value, traits: traits))
    }
}

// MARK: - Dynamic Type Modifier

/// A modifier that ensures proper Dynamic Type support
struct DynamicTypeModifier: ViewModifier {
    var style: Font.TextStyle
    var weight: Font.Weight = .regular
    var design: Font.Design = .default
    
    func body(content: Content) -> some View {
        content
            .font(.system(style, design: design).weight(weight))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

extension View {
    /// Apply Dynamic Type support with a specific text style
    func dynamicType(style: Font.TextStyle, weight: Font.Weight = .regular, design: Font.Design = .default) -> some View {
        modifier(DynamicTypeModifier(style: style, weight: weight, design: design))
    }
}

// MARK: - Haptic Feedback Modifier

/// A modifier that adds haptic feedback on tap
struct HapticFeedbackModifier: ViewModifier {
    var style: UIImpactFeedbackGenerator.FeedbackStyle = .medium
    
    func body(content: Content) -> some View {
        content
            .onTapGesture {
                let generator = UIImpactFeedbackGenerator(style: style)
                generator.impactOccurred()
            }
    }
}

extension View {
    /// Add haptic feedback on tap
    func hapticFeedback(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) -> some View {
        modifier(HapticFeedbackModifier(style: style))
    }
}

// MARK: - Long Press Gesture Modifier

/// A modifier that adds a long press gesture with haptic feedback
struct LongPressModifier: ViewModifier {
    var action: () -> Void
    var minimumDuration: Double = 0.5
    
    func body(content: Content) -> some View {
        content
            .onLongPressGesture(minimumDuration: minimumDuration) {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
                action()
            }
    }
}

extension View {
    /// Add a long press gesture with haptic feedback
    func onLongPress(perform action: @escaping () -> Void, minimumDuration: Double = 0.5) -> some View {
        modifier(LongPressModifier(action: action, minimumDuration: minimumDuration))
    }
}

// MARK: - Scale Button Style

/// A button style that scales the button when pressed
struct ScaleButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.95
    var animation: Animation = .spring(response: 0.3, dampingFraction: 0.6)
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(animation, value: configuration.isPressed)
    }
}

