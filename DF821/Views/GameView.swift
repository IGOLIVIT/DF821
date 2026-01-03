//
//  GameView.swift
//  DF821
//

import SwiftUI

struct GameView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var game = GameManager.shared
    
    let level: Int
    let difficulty: Difficulty
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(red: 0.08, green: 0.12, blue: 0.18),
                        Color(red: 0.05, green: 0.08, blue: 0.12)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Top bar
                    topBar
                        .padding(.top, 8)
                    
                    // Progress bar
                    progressBar
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    
                    // Game area
                    gameArea(geo: geo)
                        .padding(.top, 20)
                    
                    Spacer()
                    
                    // Controls
                    controls
                        .padding(.bottom, 40)
                }
                
                // Overlays
                if game.isPaused {
                    pauseOverlay
                }
                
                if game.isGameOver {
                    gameOverOverlay
                }
                
                if game.isLevelComplete {
                    levelCompleteOverlay
                }
            }
            .gesture(
                DragGesture(minimumDistance: 30, coordinateSpace: .local)
                    .onEnded { value in
                        if value.translation.width < -30 {
                            game.moveLeft()
                        } else if value.translation.width > 30 {
                            game.moveRight()
                        }
                    }
            )
        }
        .navigationBarHidden(true)
        .onAppear {
            game.startGame(level: level, difficulty: difficulty)
        }
        .onDisappear {
            game.exitGame()
        }
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            Button(action: { game.pauseGame() }) {
                Image(systemName: "pause.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.15)))
            }
            
            Spacer()
            
            Text("Level \(level)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Spacer()
            
            HStack(spacing: 4) {
                Image(systemName: "diamond.fill")
                    .foregroundColor(GameColors.secondaryGreen)
                Text("\(game.shardsCollected)")
                    .foregroundColor(.white)
                    .fontWeight(.bold)
            }
            .font(.system(size: 16))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.white.opacity(0.15)))
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Progress Bar
    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [GameColors.accentOrange, GameColors.secondaryGreen],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * game.getProgress())
            }
        }
        .frame(height: 8)
    }
    
    // MARK: - Game Area
    private func gameArea(geo: GeometryProxy) -> some View {
        let areaWidth = geo.size.width - 40
        let laneWidth = areaWidth / 3
        let areaHeight = geo.size.height * 0.5
        
        return ZStack {
            // Lane backgrounds
            HStack(spacing: 0) {
                ForEach(0..<3) { i in
                    Rectangle()
                        .fill(i == game.playerLane ? Color.white.opacity(0.1) : Color.white.opacity(0.05))
                        .frame(width: laneWidth)
                }
            }
            .frame(height: areaHeight)
            .cornerRadius(12)
            
            // Lane dividers
            HStack(spacing: 0) {
                Spacer().frame(width: laneWidth)
                Rectangle().fill(Color.white.opacity(0.1)).frame(width: 2)
                Spacer().frame(width: laneWidth - 2)
                Rectangle().fill(Color.white.opacity(0.1)).frame(width: 2)
                Spacer().frame(width: laneWidth)
            }
            .frame(height: areaHeight)
            
            // Objects
            ForEach(game.objects) { obj in
                if !obj.collected {
                    objectView(obj: obj, laneWidth: laneWidth, areaHeight: areaHeight)
                }
            }
            
            // Player
            playerView(laneWidth: laneWidth, areaHeight: areaHeight)
        }
        .frame(width: areaWidth, height: areaHeight)
        .clipped()
    }
    
    private func objectView(obj: GameObject, laneWidth: CGFloat, areaHeight: CGFloat) -> some View {
        // Calculate position
        // distance = 0 means at player position (bottom of screen)
        // distance > 0 means ahead (towards top of screen)
        let playerY = areaHeight * 0.85
        let topY = areaHeight * 0.05
        let visibleRange: CGFloat = 20 // Objects visible from distance 0 to 20
        
        let normalizedDistance = obj.distance / visibleRange
        let y = playerY - (playerY - topY) * normalizedDistance
        
        let laneCenter = CGFloat(obj.lane) * laneWidth + laneWidth / 2
        let x = laneCenter - laneWidth * 1.5 // Center the lanes
        
        return Group {
            if obj.distance > -2 && obj.distance < visibleRange + 2 {
                if obj.isObstacle {
                    // Obstacle
                    RoundedRectangle(cornerRadius: 6)
                        .fill(GameColors.dangerRed)
                        .frame(width: laneWidth * 0.7, height: 30)
                        .shadow(color: GameColors.dangerRed.opacity(0.5), radius: 8)
                        .position(x: x + laneWidth * 1.5, y: y)
                } else {
                    // Shard
                    Image(systemName: "diamond.fill")
                        .font(.system(size: 24))
                        .foregroundColor(GameColors.secondaryGreen)
                        .shadow(color: GameColors.secondaryGreen.opacity(0.5), radius: 6)
                        .position(x: x + laneWidth * 1.5, y: y)
                }
            }
        }
    }
    
    private func playerView(laneWidth: CGFloat, areaHeight: CGFloat) -> some View {
        let y = areaHeight * 0.85
        let laneCenter = CGFloat(game.playerLane) * laneWidth + laneWidth / 2
        
        return RoundedRectangle(cornerRadius: 10)
            .fill(GameColors.accentOrange)
            .frame(width: 50, height: 50)
            .shadow(color: GameColors.accentOrange.opacity(0.6), radius: 12)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.4), lineWidth: 2)
            )
            .position(x: laneCenter, y: y)
    }
    
    // MARK: - Controls
    private var controls: some View {
        HStack(spacing: 80) {
            Button(action: { game.moveLeft() }) {
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: "chevron.left")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    )
                    .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 2))
            }
            
            Button(action: { game.moveRight() }) {
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: "chevron.right")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    )
                    .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 2))
            }
        }
    }
    
    // MARK: - Pause Overlay
    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.8).ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("PAUSED")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.bottom, 20)
                
                Button(action: { game.resumeGame() }) {
                    Text("Resume")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                        .frame(width: 200, height: 50)
                        .background(RoundedRectangle(cornerRadius: 14).fill(GameColors.accentOrange))
                }
                
                Button(action: { game.restartGame() }) {
                    Text("Restart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.15)))
                }
                
                Button(action: {
                    game.exitGame()
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("Quit")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 200, height: 50)
                }
            }
            .padding(40)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color(red: 0.1, green: 0.12, blue: 0.16)))
        }
    }
    
    // MARK: - Game Over Overlay
    private var gameOverOverlay: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(GameColors.dangerRed)
                
                Text("GAME OVER")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                
                Text("You collected \(game.shardsCollected) shards")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                
                VStack(spacing: 12) {
                    Button(action: { game.restartGame() }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Try Again")
                        }
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                        .frame(width: 220, height: 54)
                        .background(RoundedRectangle(cornerRadius: 16).fill(GameColors.accentOrange))
                    }
                    
                    Button(action: {
                        game.exitGame()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Exit")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white.opacity(0.7))
                            .frame(width: 220, height: 54)
                    }
                }
            }
            .padding(40)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color(red: 0.1, green: 0.12, blue: 0.16)))
        }
    }
    
    // MARK: - Level Complete Overlay
    private var levelCompleteOverlay: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(GameColors.secondaryGreen)
                
                Text("LEVEL COMPLETE!")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                
                VStack(spacing: 8) {
                    HStack {
                        Text("Shards collected:")
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        HStack(spacing: 4) {
                            Image(systemName: "diamond.fill")
                                .foregroundColor(GameColors.secondaryGreen)
                            Text("\(game.shardsCollected)")
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                    }
                    
                    HStack {
                        Text("Bonus (×\(difficulty.shardMultiplier)):")
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text("+\(game.shardsCollected * difficulty.shardMultiplier)")
                            .foregroundColor(GameColors.accentOrange)
                            .fontWeight(.bold)
                    }
                }
                .font(.system(size: 16))
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.08)))
                
                VStack(spacing: 12) {
                    if level < 12 {
                        Button(action: {
                            game.startGame(level: level + 1, difficulty: difficulty)
                        }) {
                            HStack {
                                Text("Next Level")
                                Image(systemName: "arrow.right")
                            }
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .frame(width: 220, height: 54)
                            .background(RoundedRectangle(cornerRadius: 16).fill(GameColors.secondaryGreen))
                        }
                    }
                    
                    Button(action: {
                        game.exitGame()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Back to Menu")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 220, height: 54)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.12)))
                    }
                }
            }
            .padding(36)
            .frame(maxWidth: 320)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color(red: 0.1, green: 0.12, blue: 0.16)))
        }
    }
}

#Preview {
    GameView(level: 1, difficulty: .normal)
}
