//
//  ContentView.swift
//  DF821
//
//  Created by IGOR on 30/12/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var game = GameManager.shared
    @State private var onboardingComplete: Bool
    
    init() {
        let complete = GameManager.shared.progress.hasSeenOnboarding
        _onboardingComplete = State(initialValue: complete)
    }
    
    var body: some View {
        if onboardingComplete {
            HomeView()
        } else {
            OnboardingView(isComplete: $onboardingComplete)
        }
    }
}

#Preview {
    ContentView()
}
