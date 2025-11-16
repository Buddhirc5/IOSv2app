//
//  MainAppView.swift
//  IOSv2app
//
//  Main app wrapper with splash screen
//

import SwiftUI

struct MainAppView: View {
    @Bindable var appState: AppState
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashScreenView(onComplete: {
                    withAnimation(.easeOut(duration: 0.5)) {
                        showSplash = false
                    }
                })
                .transition(.opacity)
            } else {
                CreativeHomeView(appState: appState)
                    .transition(.scale.combined(with: .opacity))
            }
        }
    }
}
