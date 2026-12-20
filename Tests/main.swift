import Foundation

// Eseguire dalla radice con bash Tests/verify.sh
checkStrikes()
checkPunch()
for fps in [30, 60, 120] {
    let dt = 1 / CGFloat(fps)
    for style in [BattleMotion.Style.stride, .glide, .hover] {
        var pose = BattleMotion()
        pose.style = style
        for frame in 0..<(fps * 2) {
            pose.advance(dt: dt, distance: 45 * dt, radius: 12, facing: frame < fps ? 1 : -1,
                         illustrated: true, attacking: false, reduced: false)
            precondition(abs(pose.width) >= 0.72 && abs(pose.width) <= 1)
            precondition((0...3.61).contains(pose.lift))
            precondition((0.94...1.06).contains(pose.stretch))
        }
        let expected = (90 / CGFloat(31.2) - 2) * 2 * CGFloat.pi
        precondition(abs(pose.phase - expected) < 0.00001 && pose.width == -1)
        let phase = pose.phase
        for _ in 0..<fps {
            pose.advance(dt: dt, distance: 0, radius: 12, facing: -1,
                         illustrated: true, attacking: true, reduced: false)
        }
        precondition(phase == pose.phase && pose.energy < 0.00001)
    }
    print("OK", fps, "Hz")
}
for i in 0...100 {
    let value = BattleMotion.thrust(CGFloat(i) / 100)
    precondition((0...1).contains(value))
    if i == 0 || i == 100 { precondition(value == 0) }
    if i == 30 { precondition(value == 1) }
}

for fps in [30, 60, 120] {
    var previous = BattleMotion.wingPose(0)
    for i in 1...(fps * 3) {
        let time = CGFloat(i) / CGFloat(fps)
        let pose = BattleMotion.wingPose(time)
        precondition(abs(pose.shoulder - previous.shoulder) < 10 / CGFloat(fps))
        precondition(abs(pose.tip - previous.tip) < 13 / CGFloat(fps))
        if time >= 1.65 { precondition(pose == BattleMotion.wingPose(0)) }
        previous = pose
    }
}
print("OK wings")

// Rapidità di contatto dei sandali sui due lati della transizione.
for sign: CGFloat in [-1, 1] {
    let epsilon: CGFloat = 0.0001
    precondition(BattleMotion.footLift(sign * epsilon) / epsilon < 0.001)
}
precondition(BattleMotion.footLift(1) == 1 && BattleMotion.footLift(-1) == 0)
