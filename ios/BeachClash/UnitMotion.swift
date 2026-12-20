import SpriteKit
import UIKit

extension GameScene {
    func animateUnit(_ e: Entity, dt: CGFloat, reduced: Bool) {
        guard let art = e.art, let sp = e.body else { return }
        let attacking = sp.action(forKey: "atk") != nil
        let landing = sp.action(forKey: "spawn") != nil
        if !landing {
            let frames = e.dirFrames[e.dir] ?? e.walkFrames
            e.motion.advance(dt: dt, distance: e.travel, radius: e.radius, facing: e.facing,
                             illustrated: frames.isEmpty, attacking: attacking, reduced: reduced)
            art.zRotation = e.motion.roll
            art.position.y = e.motion.lift
            sp.xScale = e.motion.width
            if !attacking {
                sp.yScale = e.motion.stretch
                if !frames.isEmpty {
                    let index = Int(e.motion.phase / (2 * .pi) * CGFloat(frames.count)) % frames.count
                    let idle = e.dirFrames[e.dir]?.first ?? e.baseTexture
                    let texture = e.travel > 0 ? frames[index] : idle
                    if sp.texture !== texture { sp.texture = texture }
                }
            }
        }
        // La nebbia agisce sull'illustrazione. Evita che la base sveli la truppa.
        e.teamBase?.alpha = art.alpha
        if let shadow = e.ground {
            let height = max(0, art.position.y)
            shadow.setScale(1 + min(0.35, height * 0.021))
            shadow.alpha = art.alpha * (e.flying ? 0.54 : 1) * max(0.24, 1 - height * 0.038)
        }
    }
}
