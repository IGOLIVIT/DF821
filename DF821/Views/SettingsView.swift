//
//  SettingsView.swift
//  DF821
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var game = GameManager.shared
    @State private var showResetAlert = false
    
    var body: some View {
        ZStack {
            // Background
            Color(red: 0.08, green: 0.1, blue: 0.14).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    
                    Spacer()
                    
                    Text("Statistics")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Stats grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            StatBox(
                                icon: "flag.fill",
                                value: "\(game.progress.completedLevels.filter { $0.value.completed }.count)",
                                label: "Completed",
                                color: GameColors.secondaryGreen
                            )
                            
                            StatBox(
                                icon: "diamond.fill",
                                value: "\(game.progress.totalShards)",
                                label: "Total Shards",
                                color: GameColors.secondaryGreen
                            )
                            
                            StatBox(
                                icon: "arrow.up.circle.fill",
                                value: "\(game.progress.highestLevel)",
                                label: "Highest Level",
                                color: GameColors.accentOrange
                            )
                            
                            StatBox(
                                icon: "star.fill",
                                value: hardLevelsCount,
                                label: "Hard Completed",
                                color: GameColors.dangerRed
                            )
                        }
                        
                        // Level progress
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Level Progress")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                            
                            ForEach(game.getLevels()) { level in
                                LevelProgressRow(level: level)
                            }
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.05)))
                        
                        // Reset button
                        Button(action: { showResetAlert = true }) {
                            HStack {
                                Image(systemName: "trash")
                                Text("Reset All Progress")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.red.opacity(0.1)))
                        }
                        
                        Spacer().frame(height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                }
            }
        }
        .navigationBarHidden(true)
        .alert(isPresented: $showResetAlert) {
            Alert(
                title: Text("Reset Progress"),
                message: Text("This will delete all your progress. Are you sure?"),
                primaryButton: .destructive(Text("Reset")) {
                    game.resetProgress()
                },
                secondaryButton: .cancel()
            )
        }
    }
    
    private var hardLevelsCount: String {
        let count = game.progress.completedLevels.values.filter { $0.bestDifficulty == .hard }.count
        return "\(count)"
    }
}

struct StatBox: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(value)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .font(.system(size: 20))
            
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 80)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.05)))
    }
}

struct LevelProgressRow: View {
    let level: GameLevel
    
    var body: some View {
        HStack {
            Text("Level \(level.id)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
            if level.isCompleted {
                if let diff = level.bestDifficulty {
                    Text(diff.rawValue)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(diff.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(diff.color.opacity(0.2)))
                }
                
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(GameColors.secondaryGreen)
            } else if level.isUnlocked {
                Text("Not completed")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.4))
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "lock.fill")
                    Text("\(level.requiredShards)")
                }
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.3))
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    NavigationView {
        SettingsView()
    }
}
