// Standalone domain checks. This file lives outside the iOS target.
import Foundation

func checkThresholds() {
    var expected = 0
    var increment = 300
    for level in 1...XPLeveling.maxLevel {
        precondition(XPLeveling.xpForLevel(level) == expected)
        let at = XPLeveling.levelInfo(totalXP: expected)
        precondition(at.level == level && at.currentLevelXP == expected)
        precondition(at.progress == (level == XPLeveling.maxLevel ? 1 : 0))
        if level > 1 {
            let before = XPLeveling.levelInfo(totalXP: expected - 1)
            precondition(before.level == level - 1 && before.nextLevelXP == expected)
            precondition(before.progress > 0 && before.progress < 1)
        }
        expected += increment
        increment = Int(ceil(Double(increment) * 1.35))
    }
    precondition(XPLeveling.levelInfo(totalXP: -1).progress == 0)
    precondition(XPLeveling.levelInfo(totalXP: Int.max).level == XPLeveling.maxLevel)
    precondition(XPLeveling.totalXP(forChallenges: -1) == 0)
    precondition(XPLeveling.totalXP(forChallenges: 3) == 360)
    precondition(XPLeveling.totalXP(forChallenges: Int.max) == Int.max)
}

func checkWorkout() throws {
    let raw = TrainingPlan(name: "Test", prepareSeconds: -1, steps: [
        TrainingStep(kind: .exercise, exerciseName: "  Push up  ", durationSeconds: 3, repeatCount: 25),
        TrainingStep(kind: .exercise, exerciseName: "   ", durationSeconds: 30),
        TrainingStep(kind: .rest, durationSeconds: 80, repeatCount: 3)
    ])
    let plan = raw.normalized()
    precondition(plan.steps.count == 2 && plan.steps[0].exerciseName == "Push up")
    precondition(plan.steps[0].repeatCount == 20 && plan.steps[0].durationSeconds == 5)
    precondition(plan.steps[1].repeatCount == 1 && plan.prepareSeconds == 0)
    precondition(plan.normalized() == plan)
    let now = Date(timeIntervalSince1970: 0)
    var session = WorkoutSession(plan: raw, startedAt: now, completedAt: now.addingTimeInterval(180))
    precondition(session.totalSteps == 21 && session.workSteps == 20)
    precondition(session.totalDurationSeconds == 180 && session.totalDurationSeconds == plan.totalDurationSeconds)
    precondition(WorkoutXP.totalXP(for: [session, session]) == 60)
    let data = try JSONEncoder().encode(session)
    let restored = try JSONDecoder().decode(WorkoutSession.self, from: data)
    precondition(restored == session)
    session.totalDurationSeconds = 1
    precondition(WorkoutXP.xp(for: session) == 20)
    session.totalDurationSeconds = 0
    precondition(WorkoutXP.xp(for: session) == 0)
}

checkThresholds()
try checkWorkout()
print("Passed level boundaries, challenge arithmetic, plan cleanup, session totals, XP and persistence.")
