//
//  DifficultySelectionView.swift
//  DF821
//

import SwiftUI

struct DifficultySelectionView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var game = GameManager.shared
    @State private var selectedDifficulty: Difficulty = .normal
    @State private var showGame = false
    
    var preselectedLevel: Int?
    
    private var levelToPlay: Int {
        preselectedLevel ?? game.progress.highestLevel
    }
    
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
                    
                    Text("Select Difficulty")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                Spacer()
                
                // Level info
                VStack(spacing: 8) {
                    Text("Level \(levelToPlay)")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    
                    let levelData = GameLevel.allLevels.first { $0.id == levelToPlay }
                    Text(levelData?.name ?? "")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                // Difficulty options
                HStack(spacing: 12) {
                    ForEach(Difficulty.allCases, id: \.self) { diff in
                        DifficultyButton(
                            difficulty: diff,
                            isSelected: selectedDifficulty == diff
                        ) {
                            selectedDifficulty = diff
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Play button
                Button(action: { showGame = true }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Start")
                    }
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(RoundedRectangle(cornerRadius: 16).fill(selectedDifficulty.color))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
            
            NavigationLink(
                destination: GameView(level: levelToPlay, difficulty: selectedDifficulty),
                isActive: $showGame
            ) { EmptyView() }
        }
        .navigationBarHidden(true)
    }
}

struct DifficultyButton: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: iconName)
                    .font(.system(size: 24))
                    .foregroundColor(difficulty.color)
                
                Text(difficulty.rawValue)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.6))
                
                Text("×\(difficulty.shardMultiplier)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(difficulty.color)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 110)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? difficulty.color.opacity(0.2) : Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? difficulty.color : Color.clear, lineWidth: 2)
            )
        }
    }
    
    private var iconName: String {
        switch difficulty {
        case .easy: return "leaf.fill"
        case .normal: return "flame.fill"
        case .hard: return "bolt.fill"
        }
    }
}

#Preview {
    NavigationView {
        DifficultySelectionView()
    }
}
