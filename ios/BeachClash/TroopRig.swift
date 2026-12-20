import SpriteKit
import UIKit

protocol TroopRig: AnyObject {
    func pose(phase: CGFloat, energy: CGFloat, windup: CGFloat, strike: CGFloat, recovery: CGFloat)
}

extension Entity {
    /// Le maschere sono calibrate solo sulle illustrazioni incluse, mai su quelle scaricate.
    func prepareAnimation(_ sprite: SKSpriteNode) {
        guard !isStructure, !legacyMotion else { return }
        if range > 30 {
            let projectile = Art.projectileKind(source: sourceId, beh: beh, isTower: false)
            strikeStyle = ["water", "light", "flash"].contains(projectile) ? .beam : .ranged
        } else if flying {
            strikeStyle = .flying
        } else if motion.style == .glide {
            strikeStyle = .rider
        } else if maxHp >= 900 {
            strikeStyle = .heavy
        }
        guard walkFrames.isEmpty, dirFrames.isEmpty,
              let image = Sprites.rigSources[id], Sprites.attackFrame(id) == nil else { return }
        switch id {
        case "bagnino": rig = LifeguardRig(sprite: sprite, image: image)
        case "granchione", "granchi": rig = CrabRig(sprite: sprite, image: image, giant: id == "granchione")
        default: break
        }
    }

    /// Solo la grafica del corpo avanza. Indicatore di squadra, barra e bersaglio restano ancorati.
    func prepareContact(_ target: CGPoint, remaining: CGFloat) {
        let window: CGFloat = strikeStyle == .heavy ? 0.19 : 0.13
        guard remaining < window, strikeTime == nil, walkFrames.isEmpty, dirFrames.isEmpty else { return }
        reservingStrike = true
        anticipation = 1 - remaining / window
        aim(at: target)
    }

    func beginStrike(toward target: CGPoint) {
        aim(at: target)
        strikeTime = anticipation > 0 ? StrikePose.preparationTime(strikeStyle, fraction: 1) : 0
        anticipation = 0
    }

    private func aim(at target: CGPoint) {
        let dx = target.x - pos.x, dy = target.y - pos.y
        let distance = max(0.01, hypot(dx, dy))
        strikeVector = CGPoint(x: dx / distance, y: dy / distance)
    }

    func composePose(sprite: SKSpriteNode, art: SKNode, dt: CGFloat, reduced: Bool) {
        let strength: CGFloat = reduced ? 0.2 : 1
        let weight = motion.energy * strength
        // Il piede portante resta sotto il bacino. Piccolo trasferimento laterale del peso.
        let stride = motion.style == .stride
        let shift = stride ? radius * 0.075 * sin(motion.phase) * weight : 0
        if !reservingStrike { anticipation = max(0, anticipation - dt * 10) }
        let charge: CGFloat? = anticipation > 0 ? StrikePose.preparationTime(strikeStyle, fraction: anticipation) : nil
        let pose = (strikeTime ?? charge).map { StrikePose(style: strikeStyle, elapsed: $0) }
        let reach = (pose?.reach ?? 0) * radius * strength
        let lift = (pose?.lift ?? 0) * radius * strength
        let tilt = (pose?.lean ?? 0) * facing * strength
        let stretch = 1 + ((pose?.stretch ?? 1) - 1) * strength
        let drive = stride ? 0.043 * facing * weight : 0
        art.position = CGPoint(x: shift + strikeVector.x * reach,
                               y: motion.lift + lift + strikeVector.y * reach)
        art.zRotation = motion.roll * (rig == nil ? 1 : 0.55) - tilt - drive
        sprite.yScale = motion.stretch * stretch
        sprite.xScale = motion.width / sqrt(stretch)
        rig?.pose(phase: motion.phase, energy: weight, windup: (pose?.windup ?? 0) * strength,
                  strike: (pose?.strike ?? 0) * strength, recovery: (pose?.recovery ?? 0) * strength)
        if let time = strikeTime {
            let next = time + dt
            strikeTime = next <= StrikePose.duration(strikeStyle) ? next : nil
        }
    }
}
