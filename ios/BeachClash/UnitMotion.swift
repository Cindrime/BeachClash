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
                             illustrated: frames.isEmpty, attacking: attacking || e.strikeTime != nil, reduced: reduced)
            if !e.legacyMotion && !attacking && frames.isEmpty {
                e.composePose(sprite: sp, art: art, dt: dt, reduced: reduced)
            } else {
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
        }
        // La nebbia agisce sull'illustrazione. Evita che la base sveli la truppa.
        e.teamBase?.alpha = art.alpha
        if let shadow = e.ground {
            let height = max(0, landing ? art.position.y : e.motion.lift)
            shadow.setScale(1 + min(0.35, height * 0.021))
            shadow.alpha = art.alpha * (e.flying ? 0.54 : 1) * max(0.24, 1 - height * 0.038)
        }
    }
}

extension Art {
    /// La sovrapposizione sul gomito evita fessure durante la flessione.
    static func addWings(to bird: SKNode, radius: CGFloat) {
        let wing = Sprites.gullWing(radius)
        let arm = SKTexture(rect: CGRect(x: 0, y: 0, width: 0.59, height: 1), in: wing)
        let feathers = SKTexture(rect: CGRect(x: 0.51, y: 0, width: 0.49, height: 1), in: wing)
        let span = radius * 2.2
        let delay = Double.random(in: 0...0.32)
        for side in [-1, 1] as [CGFloat] {
            let shoulder = SKSpriteNode(texture: arm)
            shoulder.anchorPoint = CGPoint(x: 0, y: 0.5)
            shoulder.size = CGSize(width: span * 0.59, height: radius)
            shoulder.position = CGPoint(x: side * radius * 0.3, y: radius * 0.1)
            shoulder.xScale = side
            shoulder.zRotation = side * 0.12
            bird.addChild(shoulder)
            let tip = SKSpriteNode(texture: feathers)
            tip.anchorPoint = CGPoint(x: 0.08, y: 0.5)
            tip.size = CGSize(width: span * 0.49, height: radius)
            tip.position.x = span * 0.55
            tip.zRotation = -0.29
            shoulder.addChild(tip)
            if !UIAccessibility.isReduceMotionEnabled {
                let flap = SKAction.customAction(withDuration: 2.4) { [weak tip] node, time in
                    let pose = BattleMotion.wingPose(time)
                    node.zRotation = side * pose.shoulder
                    tip?.zRotation = pose.tip
                }
                shoulder.run(.sequence([.wait(forDuration: delay), .repeatForever(flap)]))
            }
        }
    }
}
