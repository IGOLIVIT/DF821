//
//  OnboardingView.swift
//  DF821
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var game = GameManager.shared
    @Binding var isComplete: Bool
    @State private var currentPage = 0
    
    private let pages = [
        OnboardingPage(
            icon: "arrow.left.and.right",
            title: "Switch Lanes",
            description: "Swipe or tap the arrows to move between lanes and avoid obstacles."
        ),
        OnboardingPage(
            icon: "diamond.fill",
            title: "Collect Shards",
            description: "Gather energy shards on your path to unlock new levels."
        ),
        OnboardingPage(
            icon: "trophy.fill",
            title: "Complete Levels",
            description: "Finish levels on higher difficulties for bonus rewards."
        )
    ]
    
    var body: some View {
        ZStack {
            // Background
            Color(red: 0.08, green: 0.1, blue: 0.14).ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        pageView(pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Dots
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? GameColors.accentOrange : Color.white.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 30)
                
                // Button
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        game.completeOnboarding()
                        isComplete = true
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "Continue" : "Get Started")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(RoundedRectangle(cornerRadius: 16).fill(GameColors.accentOrange))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
    }
    
    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(GameColors.accentOrange.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: page.icon)
                    .font(.system(size: 50, weight: .semibold))
                    .foregroundColor(GameColors.accentOrange)
            }
            
            VStack(spacing: 12) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(page.description)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            Spacer()
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}

#Preview {
    OnboardingView(isComplete: .constant(false))
}
