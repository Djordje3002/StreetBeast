import Foundation

struct XPLeveling {
    static let maxLevel = 10
    static let xpPerChallenge = 120
    static let baseXPIncrement = 300
    static let incrementGrowth: Double = 1.35

    struct LevelInfo: Equatable {
        let level: Int
        let progress: Double
        let currentLevelXP: Int
        let nextLevelXP: Int
    }

    static func totalXP(forChallenges completedChallenges: Int) -> Int {
        let (xp, overflow) = max(0, completedChallenges).multipliedReportingOverflow(by: xpPerChallenge)
        return overflow ? Int.max : xp
    }

    // Build the same rounded progression once, indexed by level minus one.
    private static let thresholds: [Int] = {
        var values = [0]
        var increment = baseXPIncrement
        for index in 1..<maxLevel {
            values.append(values[index - 1] + increment)
            increment = max(increment + 1, Int((Double(increment) * incrementGrowth).rounded(.up)))
        }
        return values
    }()

    static func xpForLevel(_ level: Int) -> Int {
        thresholds[min(max(level, 1), maxLevel) - 1]
    }

    static func levelInfo(totalXP: Int) -> LevelInfo {
        let xp = max(0, totalXP)
        let index = thresholds.lastIndex(where: { $0 <= xp }) ?? 0
        let current = thresholds[index]
        let next = thresholds[min(index + 1, thresholds.count - 1)]
        let progress = current == next ? 1.0 : Double(xp - current) / Double(next - current)
        return LevelInfo(level: index + 1, progress: progress, currentLevelXP: current, nextLevelXP: next)
    }
}
