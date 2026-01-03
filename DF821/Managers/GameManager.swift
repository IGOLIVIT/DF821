//
//  GameManager.swift
//  DF821
//

import Foundation
import SwiftUI
import Combine

class GameManager: ObservableObject {
    static let shared = GameManager()
    
    // MARK: - Published Properties
    @Published var progress: PlayerProgress
    @Published var currentLevel: Int = 1
    @Published var currentDifficulty: Difficulty = .normal
    @Published var playerLane: Int = 1
    @Published var objects: [GameObject] = []
    @Published var distanceTraveled: CGFloat = 0
    @Published var shardsCollected: Int = 0
    @Published var isPlaying: Bool = false
    @Published var isPaused: Bool = false
    @Published var isGameOver: Bool = false
    @Published var isLevelComplete: Bool = false
    
    // MARK: - Private
    private let saveKey = "CrosswayProgress"
    private var displayLink: CADisplayLink?
    private var lastTime: CFTimeInterval = 0
    private var levelLength: CGFloat = 0
    
    // MARK: - Init
    private init() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode(PlayerProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = PlayerProgress()
        }
    }
    
    // MARK: - Save
    func save() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    func resetProgress() {
        progress = PlayerProgress()
        save()
    }
    
    func completeOnboarding() {
        progress.hasSeenOnboarding = true
        save()
    }
    
    // MARK: - Game Control
    func startGame(level: Int, difficulty: Difficulty) {
        currentLevel = level
        currentDifficulty = difficulty
        playerLane = 1
        objects = []
        distanceTraveled = 0
        shardsCollected = 0
        isPlaying = true
        isPaused = false
        isGameOver = false
        isLevelComplete = false
        
        let levelData = GameLevel.allLevels.first { $0.id == level } ?? GameLevel.allLevels[0]
        levelLength = CGFloat(levelData.length)
        
        generateObjects(for: levelData)
        startLoop()
    }
    
    func pauseGame() {
        isPaused = true
        stopLoop()
    }
    
    func resumeGame() {
        isPaused = false
        startLoop()
    }
    
    func restartGame() {
        startGame(level: currentLevel, difficulty: currentDifficulty)
    }
    
    func exitGame() {
        stopLoop()
        isPlaying = false
        objects = []
    }
    
    func moveLeft() {
        if playerLane > 0 && isPlaying && !isPaused && !isGameOver {
            playerLane -= 1
        }
    }
    
    func moveRight() {
        if playerLane < 2 && isPlaying && !isPaused && !isGameOver {
            playerLane += 1
        }
    }
    
    // MARK: - Object Generation
    private func generateObjects(for level: GameLevel) {
        var newObjects: [GameObject] = []
        
        // Generate obstacles
        for i in 0..<level.obstacleCount {
            let lane = Int.random(in: 0...2)
            // Spread obstacles evenly across the level, starting at distance 15
            let distance = 15.0 + CGFloat(i) * (CGFloat(level.length) / CGFloat(level.obstacleCount))
            newObjects.append(GameObject(lane: lane, distance: distance, isObstacle: true))
        }
        
        // Generate shards (more than obstacles, in different positions)
        let shardCount = level.obstacleCount + 10
        for i in 0..<shardCount {
            let lane = Int.random(in: 0...2)
            let distance = 10.0 + CGFloat(i) * (CGFloat(level.length) / CGFloat(shardCount)) + CGFloat.random(in: 2...5)
            
            // Don't place shard on obstacle
            let hasObstacle = newObjects.contains { obj in
                obj.isObstacle && obj.lane == lane && abs(obj.distance - distance) < 3
            }
            
            if !hasObstacle {
                newObjects.append(GameObject(lane: lane, distance: distance, isObstacle: false))
            }
        }
        
        objects = newObjects
    }
    
    // MARK: - Game Loop
    private func startLoop() {
        stopLoop()
        lastTime = CACurrentMediaTime()
        displayLink = CADisplayLink(target: self, selector: #selector(gameLoop))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    private func stopLoop() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    @objc private func gameLoop() {
        guard isPlaying && !isPaused && !isGameOver && !isLevelComplete else { return }
        
        let currentTime = CACurrentMediaTime()
        let deltaTime = currentTime - lastTime
        lastTime = currentTime
        
        let speed = currentDifficulty.speed
        let movement = CGFloat(deltaTime) * speed
        
        // Move forward
        distanceTraveled += movement
        
        // Update objects (they get closer as we move forward)
        for i in 0..<objects.count {
            objects[i].distance -= movement
        }
        
        // Check collisions and collections
        for i in 0..<objects.count {
            let obj = objects[i]
            
            // Object is at player position when distance is between -1 and 1
            if obj.distance < 1.5 && obj.distance > -1.5 {
                if obj.lane == playerLane {
                    if obj.isObstacle {
                        // Hit obstacle!
                        gameOver()
                        return
                    } else if !obj.collected {
                        // Collect shard
                        objects[i].collected = true
                        shardsCollected += 1
                    }
                }
            }
        }
        
        // Remove objects that are far behind
        objects.removeAll { $0.distance < -5 }
        
        // Check level complete
        if distanceTraveled >= levelLength {
            levelComplete()
        }
    }
    
    private func gameOver() {
        isGameOver = true
        isPlaying = false
        stopLoop()
    }
    
    private func levelComplete() {
        isLevelComplete = true
        isPlaying = false
        stopLoop()
        
        let earnedShards = shardsCollected * currentDifficulty.shardMultiplier
        progress.completeLevel(currentLevel, difficulty: currentDifficulty, shards: earnedShards)
        save()
    }
    
    // MARK: - Helpers
    func getLevels() -> [GameLevel] {
        GameLevel.allLevels.map { level in
            var l = level
            l.isUnlocked = progress.isLevelUnlocked(level)
            l.isCompleted = progress.completedLevels[level.id]?.completed ?? false
            l.bestDifficulty = progress.completedLevels[level.id]?.bestDifficulty
            return l
        }
    }
    
    func getProgress() -> CGFloat {
        guard levelLength > 0 else { return 0 }
        return min(distanceTraveled / levelLength, 1.0)
    }
}
