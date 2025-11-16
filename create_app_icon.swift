#!/usr/bin/env swift

import AppKit
import CoreGraphics

// Create a beautiful app icon for WriterMood
func createAppIcon() {
    let size: CGFloat = 1024
    let image = NSImage(size: NSSize(width: size, height: size))
    
    image.lockFocus()
    
    let ctx = NSGraphicsContext.current!.cgContext
    
    // Gradient background
    let gradient = CGGradient(
        colorsSpace: CGColorSpaceCreateDeviceRGB(),
        colors: [
            CGColor(red: 0.5, green: 0.3, blue: 0.9, alpha: 1.0),
            CGColor(red: 0.3, green: 0.6, blue: 0.9, alpha: 1.0),
            CGColor(red: 0.6, green: 0.4, blue: 0.95, alpha: 1.0)
        ] as CFArray,
        locations: [0, 0.5, 1]
    )!
    
    ctx.drawLinearGradient(
        gradient,
        start: CGPoint(x: 0, y: 0),
        end: CGPoint(x: size, y: size),
        options: []
    )
    
    // White circle glow
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.2))
    ctx.fillEllipse(in: CGRect(x: size * 0.2, y: size * 0.2, width: size * 0.6, height: size * 0.6))
    
    // Draw brain icon (simplified as a circle with pattern)
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.9))
    ctx.setLineWidth(30)
    ctx.strokeEllipse(in: CGRect(x: size * 0.3, y: size * 0.25, width: size * 0.4, height: size * 0.5))
    
    // Draw pen symbol
    ctx.setLineWidth(25)
    ctx.move(to: CGPoint(x: size * 0.35, y: size * 0.65))
    ctx.addLine(to: CGPoint(x: size * 0.65, y: size * 0.35))
    ctx.strokePath()
    
    image.unlockFocus()
    
    // Save to file
    if let tiffData = image.tiffRepresentation,
       let bitmapImage = NSBitmapImageRep(data: tiffData),
       let pngData = bitmapImage.representation(using: .png, properties: [:]) {
        
        let fileURL = URL(fileURLWithPath: "IOSv2app/Assets.xcassets/AppIcon.appiconset/icon-1024.png")
        try? pngData.write(to: fileURL)
        print("✅ App icon created!")
    }
}

createAppIcon()

