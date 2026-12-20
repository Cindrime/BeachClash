import Foundation

func checkStrikes() {
    for style in StrikePose.Style.allCases {
        let end = StrikePose.duration(style)
        let hit: CGFloat
        switch style {
        case .ranged: hit = 0.17
        case .beam: hit = 0.10
        case .heavy, .rider: hit = 0.080
        case .light, .flying: hit = 0.069
        }
        let contact = StrikePose(style: style, elapsed: hit)
        precondition(contact.strike == 1 && contact.reach > 0)
        for t in [-0.1, 0, end, end + 0.1] {
            let p = StrikePose(style: style, elapsed: t)
            precondition(p.windup == 0 && p.strike == 0 && p.recovery == 0)
            precondition(p.lean == 0 && p.stretch == 1 && p.lift == 0 && p.reach == 0)
        }
        if style != .ranged && style != .beam {
            let atHit = StrikePose.preparationTime(style, fraction: 1)
            precondition(abs(atHit + (style == .light ? 0.006 : 0.017) - hit) < 0.00001)
            let nearContact = StrikePose(style: style, elapsed: atHit)
            precondition(nearContact.strike > 0.6)
            var previous: CGFloat = 0
            for i in 0...100 {
                let t = StrikePose.preparationTime(style, fraction: CGFloat(i) / 100)
                precondition(t >= previous && t <= hit)
                previous = t
            }
        }
        for fps in [30, 60, 120] {
            var load: CGFloat = 0, attack: CGFloat = 0, recoil: CGFloat = 0
            for i in 0...Int(ceil(end * CGFloat(fps))) {
                let p = StrikePose(style: style, elapsed: CGFloat(i) / CGFloat(fps))
                precondition(p.windup >= 0 && p.strike >= 0 && p.recovery >= 0)
                precondition(p.windup + p.strike + p.recovery <= 1.00001)
                precondition(abs(p.lean) <= 0.27 && (0.87...1.11).contains(p.stretch))
                precondition(abs(p.reach) <= 0.75 && abs(p.lift) <= 0.32)
                load = max(load, p.windup)
                attack = max(attack, p.strike)
                recoil = max(recoil, p.recovery)
            }
            precondition(load > 0.8 && attack > 0.99 && recoil > 0.9)
        }
    }
    print("OK strikes")
}

// Cerca il salto più grande del braccio anche con impatto fra due frame.
func checkPunch() {
    let window = StrikePose.preparationWindow(.light)
    for fps in [30, 60, 120] {
        let dt = 1 / CGFloat(fps)
        var peak: CGFloat = 0
        for offset in 0..<20 {
            var last: CGFloat = 0
            for i in -fps...fps {
                let t = (CGFloat(i) + CGFloat(offset) / 20) * dt
                let elapsed = StrikePose.preparationTime(.light, fraction: 1 + t / window) + max(0, t)
                let pose = StrikePose(style: .light, elapsed: elapsed)
                let arm = 2.36 * pose.strike - 0.47 * pose.windup - 0.14 * pose.recovery
                peak = max(peak, abs(arm - last))
                last = arm
            }
        }
        print("Punch", fps, "Hz, max degrees", peak * 180 / .pi)
        precondition(peak / dt < 36)
    }
}
