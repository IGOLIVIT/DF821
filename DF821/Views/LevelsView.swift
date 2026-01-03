//
//  LevelsView.swift
//  DF821
//

import SwiftUI

struct LevelsView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var game = GameManager.shared
    @State private var selectedLevel: Int?
    @State private var showDifficulty = false
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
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
                    
                    Text("Levels")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Shards
                    HStack(spacing: 4) {
                        Image(systemName: "diamond.fill")
                            .foregroundColor(GameColors.secondaryGreen)
                        Text("\(game.progress.totalShards)")
                            .fontWeight(.semibold)
                    }
                    .font(.system(size: 14))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.1)))
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                // Grid
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(game.getLevels()) { level in
                            LevelCell(level: level) {
                                if level.isUnlocked {
                                    selectedLevel = level.id
                                    showDifficulty = true
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
            }
            
            NavigationLink(
                destination: DifficultySelectionView(preselectedLevel: selectedLevel),
                isActive: $showDifficulty
            ) { EmptyView() }
        }
        .navigationBarHidden(true)
    }
}

struct LevelCell: View {
    let level: GameLevel
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(level.id)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(level.isUnlocked ? .white : .white.opacity(0.3))
                    
                    Spacer()
                    
                    if !level.isUnlocked {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.white.opacity(0.3))
                    } else if level.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(GameColors.secondaryGreen)
                    }
                }
                
                Text(level.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(level.isUnlocked ? .white : .white.opacity(0.4))
                
                Text(level.description)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(level.isUnlocked ? 0.5 : 0.3))
                    .lineLimit(1)
                
                Spacer()
                
                if !level.isUnlocked {
                    HStack(spacing: 2) {
                        Image(systemName: "diamond.fill")
                            .font(.system(size: 10))
                        Text("\(level.requiredShards)")
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundColor(.white.opacity(0.4))
                } else if let diff = level.bestDifficulty {
                    Text(diff.rawValue)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(diff.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(diff.color.opacity(0.2)))
                }
            }
            .padding(14)
            .frame(height: 140)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(level.isUnlocked ? Color.white.opacity(0.08) : Color.white.opacity(0.03))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(level.isUnlocked ? Color.white.opacity(0.1) : Color.clear, lineWidth: 1)
            )
        }
        .disabled(!level.isUnlocked)
    }
}

#Preview {
    NavigationView {
        LevelsView()
    }
}
