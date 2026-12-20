import Foundation

/// Stato solo visivo. La fase avanza con i punti percorsi, anche sotto rallentamento.
struct BattleMotion {
    enum Style { case stride, glide, hover }
    var style: Style = .stride
    var clock: CGFloat = 0
    var phase: CGFloat = 0
    var turn: CGFloat = 1
    private(set) var energy: CGFloat = 0
    private(set) var lift: CGFloat = 0
    private(set) var roll: CGFloat = 0
    private(set) var stretch: CGFloat = 1

    // Girata a tre quarti: cambia profilo senza schiacciare la sagoma a zero.
    var width: CGFloat {
        let w = 0.72 + 0.28 * abs(turn)
        return turn < 0 ? -w : w
    }

    mutating func advance(dt: CGFloat, distance: CGFloat, radius: CGFloat, facing: CGFloat,
                          illustrated: Bool, attacking: Bool, reduced: Bool) {
        let blend = 1 - exp(-16 * dt)
        turn += max(-18 * dt, min(18 * dt, facing - turn))
        clock += dt * (style == .hover ? 4.1 : 2.9)
        let stride = max(18, min(42, radius * 2.6))
        phase = (phase + distance * 2 * .pi / stride).truncatingRemainder(dividingBy: 2 * .pi)
        let target: CGFloat = distance > 0 && !attacking ? 1 : 0
        energy += (target - energy) * blend
        let strength: CGFloat = reduced ? 0.2 : (illustrated ? 1 : 0.45)
        let gait = strength * energy
        let breath = sin(clock) * strength * (1 - energy)
        let step = sin(phase)
        let rise = step * step
        switch style {
        case .stride:
            lift = rise * min(2.6, radius * 0.2) * gait
            roll = step * 0.087 * gait
            stretch = 1 + (rise - 0.44) * 0.075 * gait + breath * 0.022
        case .glide:
            lift = (1 + sin(phase)) * 0.42 * gait
            roll = (0.023 * step - 0.046 * facing) * gait
            stretch = 1
        case .hover:
            lift = (1 + sin(clock)) * 1.8 * strength
            roll = cos(clock) * 0.043 * strength - 0.094 * facing * gait
            stretch = 1 + breath * 0.014
        }
    }

    /// Rientro del piede con velocità nulla al contatto e al culmine.
    static func footLift(_ swing: CGFloat) -> CGFloat {
        let t = max(0, swing)
        return t * t
    }

    static func thrust(_ progress: CGFloat) -> CGFloat {
        let t = max(0, min(1, progress))
        let x = t < 0.3 ? t / 0.3 : (1 - t) / 0.7
        return x * x * (3 - 2 * x)
    }
}

extension BattleMotion {
    /// Cinque battiti seguiti da una planata. La punta segue la spalla con ritardo.
    static func wingPose(_ seconds: CGFloat) -> (shoulder: CGFloat, tip: CGFloat) {
        let t = max(0, min(1, seconds / 1.65))
        let phase = t * 10 * CGFloat.pi
        let ramp = min(1, min(t, 1 - t) * 8)
        let weight = ramp * ramp * (3 - 2 * ramp)
        return (0.12 + 0.39 * sin(phase) * weight,
                -0.29 + 0.51 * sin(phase - 1.04) * weight)
    }
}
