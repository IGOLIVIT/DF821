//
//  GameModels.swift
//  DF821
//

import SwiftUI
import Combine

// MARK: - Theme Colors
struct GameColors {
    static let primaryBackground = Color(red: 0.118, green: 0.165, blue: 0.220)
    static let accentOrange = Color(red: 0.941, green: 0.698, blue: 0.196)
    static let secondaryGreen = Color(red: 0.247, green: 0.765, blue: 0.424)
    static let dangerRed = Color(red: 0.9, green: 0.3, blue: 0.3)
}

// MARK: - Difficulty
enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var speed: CGFloat {
        switch self {
        case .easy: return 3.0
        case .normal: return 4.5
        case .hard: return 6.0
        }
    }
    
    var shardMultiplier: Int {
        switch self {
        case .easy: return 1
        case .normal: return 2
        case .hard: return 3
        }
    }
    
    var color: Color {
        switch self {
        case .easy: return GameColors.secondaryGreen
        case .normal: return GameColors.accentOrange
        case .hard: return GameColors.dangerRed
        }
    }
}

// MARK: - Level
struct GameLevel: Identifiable, Codable {
    let id: Int
    let name: String
    let description: String
    let requiredShards: Int
    let obstacleCount: Int
    let length: Int
    
    var isUnlocked: Bool = false
    var isCompleted: Bool = false
    var bestDifficulty: Difficulty? = nil
    
    static let allLevels: [GameLevel] = [
        GameLevel(id: 1, name: "Beginning", description: "Learn the basics", requiredShards: 0, obstacleCount: 8, length: 50),
        GameLevel(id: 2, name: "Warm Up", description: "A bit faster", requiredShards: 0, obstacleCount: 12, length: 60),
        GameLevel(id: 3, name: "Getting Real", description: "More obstacles", requiredShards: 15, obstacleCount: 15, length: 70),
        GameLevel(id: 4, name: "Challenge", description: "Stay focused", requiredShards: 35, obstacleCount: 18, length: 80),
        GameLevel(id: 5, name: "Intense", description: "Quick reflexes", requiredShards: 60, obstacleCount: 22, length: 90),
        GameLevel(id: 6, name: "Expert", description: "For skilled players", requiredShards: 90, obstacleCount: 25, length: 100),
        GameLevel(id: 7, name: "Master", description: "True challenge", requiredShards: 130, obstacleCount: 28, length: 110),
        GameLevel(id: 8, name: "Legend", description: "Legendary difficulty", requiredShards: 180, obstacleCount: 32, length: 120),
        GameLevel(id: 9, name: "Extreme", description: "Extreme precision", requiredShards: 240, obstacleCount: 36, length: 130),
        GameLevel(id: 10, name: "Insane", description: "Nearly impossible", requiredShards: 310, obstacleCount: 40, length: 140),
        GameLevel(id: 11, name: "Ultimate", description: "The ultimate test", requiredShards: 400, obstacleCount: 45, length: 150),
        GameLevel(id: 12, name: "Infinity", description: "Endless glory", requiredShards: 500, obstacleCount: 50, length: 180)
    ]
}

// MARK: - Game Object
struct GameObject: Identifiable {
    let id = UUID()
    var lane: Int          // 0, 1, or 2
    var distance: CGFloat  // Distance from player (decreases as object approaches)
    var isObstacle: Bool   // true = obstacle, false = shard
    var collected: Bool = false
}

// MARK: - Player Progress
struct PlayerProgress: Codable {
    var totalShards: Int = 0
    var highestLevel: Int = 1
    var completedLevels: [Int: LevelResult] = [:]
    var hasSeenOnboarding: Bool = false
    
    struct LevelResult: Codable {
        var completed: Bool = false
        var bestDifficulty: Difficulty? = nil
    }
    
    mutating func completeLevel(_ id: Int, difficulty: Difficulty, shards: Int) {
        totalShards += shards
        
        if id >= highestLevel {
            highestLevel = min(id + 1, 12)
        }
        
        var result = completedLevels[id] ?? LevelResult()
        result.completed = true
        
        if let current = result.bestDifficulty {
            let order: [Difficulty] = [.easy, .normal, .hard]
            if let ci = order.firstIndex(of: current), let ni = order.firstIndex(of: difficulty), ni > ci {
                result.bestDifficulty = difficulty
            }
        } else {
            result.bestDifficulty = difficulty
        }
        
        completedLevels[id] = result
    }
    
    func isLevelUnlocked(_ level: GameLevel) -> Bool {
        if level.id == 1 { return true }
        return totalShards >= level.requiredShards && highestLevel >= level.id
    }
}
