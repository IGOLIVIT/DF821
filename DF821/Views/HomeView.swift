//
//  HomeView.swift
//  DF821
//

import SwiftUI

struct HomeView: View {
    @StateObject private var game = GameManager.shared
    @State private var showLevels = false
    @State private var showSettings = false
    @State private var showDifficulty = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(red: 0.1, green: 0.14, blue: 0.2),
                        Color(red: 0.06, green: 0.08, blue: 0.12)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Logo
                    VStack(spacing: 16) {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(GameColors.accentOrange)
                            .frame(width: 90, height: 90)
                            .shadow(color: GameColors.accentOrange.opacity(0.5), radius: 20, y: 10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
                            )
                        
                        Text("Crossway Odyssey")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    // Buttons
                    VStack(spacing: 14) {
                        Button(action: { showDifficulty = true }) {
                            HStack {
                                Image(systemName: "play.fill")
                                Text("Play")
                            }
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(RoundedRectangle(cornerRadius: 16).fill(GameColors.accentOrange))
                        }
                        
                        Button(action: { showLevels = true }) {
                            HStack {
                                Image(systemName: "square.grid.2x2")
                                Text("Levels")
                            }
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.1)))
                        }
                        
                        Button(action: { showSettings = true }) {
                            HStack {
                                Image(systemName: "gearshape")
                                Text("Stats")
                            }
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.1)))
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    Spacer()
                    
                    // Stats
                    HStack(spacing: 32) {
                        VStack(spacing: 4) {
                            Text("\(game.progress.highestLevel)")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(GameColors.accentOrange)
                            Text("Level")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        
                        Rectangle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 1, height: 40)
                        
                        VStack(spacing: 4) {
                            HStack(spacing: 4) {
                                Image(systemName: "diamond.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(GameColors.secondaryGreen)
                                Text("\(game.progress.totalShards)")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(GameColors.secondaryGreen)
                            }
                            Text("Shards")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                    .padding(.vertical, 20)
                    .padding(.horizontal, 40)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.05)))
                    
                    Spacer().frame(height: 40)
                }
                
                // Navigation
                NavigationLink(destination: LevelsView(), isActive: $showLevels) { EmptyView() }
                NavigationLink(destination: SettingsView(), isActive: $showSettings) { EmptyView() }
                NavigationLink(destination: DifficultySelectionView(), isActive: $showDifficulty) { EmptyView() }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

#Preview {
    HomeView()
}
