import SpriteKit
import UIKit

// Un'unica striscia di maschere bianche. Il colore viene applicato dallo
// sprite, così lo stesso materiale serve per entrambe le squadre.
enum CombatStamp: Int, CaseIterable {
    case foam, grit, streak, drop, ripple, star4, star5, star6

    private static let textures: [SKTexture] = {
        let side: CGFloat = 32
        let count = CGFloat(allCases.count)
        let sheet = Sprites.make("combat-stamps", CGSize(width: side * count, height: side)) { g, _ in
            g.setFillColor(UIColor.white.cgColor)
            g.setStrokeColor(UIColor.white.cgColor)
            g.setLineJoin(.round)
            for stamp in allCases {
                g.saveGState()
                g.translateBy(x: (CGFloat(stamp.rawValue) + 0.5) * side, y: side / 2)
                switch stamp {
                case .foam:
                    if let grad = Sprites.gradient([.white, UIColor(white: 1, alpha: 0.72), UIColor(white: 1, alpha: 0)], [0, 0.52, 1]) {
                        g.drawRadialGradient(grad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 15, options: [])
                    }
                case .grit:
                    g.move(to: CGPoint(x: -13, y: -3))
                    g.addLine(to: CGPoint(x: -2, y: -14))
                    g.addLine(to: CGPoint(x: 13, y: -7))
                    g.addLine(to: CGPoint(x: 9, y: 11))
                    g.addLine(to: CGPoint(x: -8, y: 8))
                    g.fillPath()
                case .streak:
                    g.move(to: CGPoint(x: -15, y: 0))
                    g.addLine(to: CGPoint(x: 9, y: -5))
                    g.addQuadCurve(to: CGPoint(x: 9, y: 5), control: CGPoint(x: 20, y: 0))
                    g.fillPath()
                case .drop:
                    g.fillEllipse(in: CGRect(x: -14, y: -9, width: 28, height: 18))
                case .ripple:
                    g.setLineWidth(2.2)
                    g.strokeEllipse(in: CGRect(x: -13, y: -13, width: 26, height: 26))
                case .star4, .star5, .star6:
                    let n = stamp == .star4 ? 4 : (stamp == .star5 ? 5 : 6)
                    for i in 0..<(n * 2) {
                        let a = CGFloat(i) * .pi / CGFloat(n) - .pi / 2
                        let r: CGFloat = i.isMultiple(of: 2) ? 15 : 6
                        let q = CGPoint(x: cos(a) * r, y: sin(a) * r)
                        if i == 0 { g.move(to: q) } else { g.addLine(to: q) }
                    }
                    g.fillPath()
                }
                g.restoreGState()
            }
        }
        return allCases.map { stamp in
            SKTexture(rect: CGRect(x: CGFloat(stamp.rawValue) / count, y: 0, width: 1 / count, height: 1), in: sheet)
        }
    }()

    func sprite(_ color: UIColor, diameter: CGFloat) -> SKSpriteNode {
        let s = SKSpriteNode(texture: Self.textures[rawValue], color: color, size: CGSize(width: diameter, height: diameter))
        s.colorBlendFactor = 1
        return s
    }
}

extension GameScene {
    /// Un solo orologio per l'intero spruzzo. La gravità curva sia la traiettoria
    /// sia la direzione delle gocce, indipendentemente dal frame rate.
    func scatter(_ stamp: CombatStamp, at p: CGPoint, colors: [UIColor], count: Int,
                 reach: CGFloat, diameter: ClosedRange<CGFloat>, depth: CGFloat = 80) {
        let reduced = UIAccessibility.isReduceMotionEnabled
        let economy = ProcessInfo.processInfo.isLowPowerModeEnabled
        let n = max(1, count / (reduced ? 3 : (economy ? 2 : 1)))
        let duration: CGFloat = reduced ? 0.16 : (stamp == .streak ? 0.18 : (stamp == .foam ? 0.42 : 0.32))
        let radius = reach * (reduced ? 0.4 : 1)
        let cloud = SKNode()
        cloud.position = p
        cloud.zPosition = depth
        fx.addChild(cloud)
        let phase = CGFloat.random(in: 0...(2 * .pi))
        var particles: [(sprite: SKSpriteNode, dx: CGFloat, dy: CGFloat, spin: CGFloat)] = []
        particles.reserveCapacity(n)
        for i in 0..<n {
            let a = phase + (CGFloat(i) + CGFloat.random(in: -0.22...0.22)) * 2 * .pi / CGFloat(n)
            let d = radius * CGFloat.random(in: 0.58...1)
            let s = stamp.sprite(colors[i % colors.count], diameter: CGFloat.random(in: diameter))
            s.zRotation = a
            cloud.addChild(s)
            particles.append((s, d * cos(a), d * sin(a), CGFloat.random(in: -4...4)))
        }
        let gravity: CGFloat = stamp == .drop || stamp == .grit ? radius * 0.85 : 0
        let animate = SKAction.customAction(withDuration: TimeInterval(duration)) { _, elapsed in
            let t = min(1, elapsed / duration)
            let travel = gravity > 0 ? t : t * (2 - t)
            let lift = gravity * t * (1 - t)
            let scale = stamp == .foam ? 0.6 + t : 1 - t * t * 0.8
            for bit in particles {
                let s = bit.sprite
                s.position = CGPoint(x: bit.dx * travel, y: bit.dy * travel + lift)
                s.alpha = 1 - t * t
                s.setScale(scale)
                if stamp == .drop { s.zRotation = atan2(bit.dy + gravity * (1 - 2 * t), bit.dx) }
                if stamp == .grit { s.zRotation = bit.spin * t }
            }
        }
        cloud.run(.sequence([animate, .removeFromParent()]))
    }

    func impactRing(at p: CGPoint, color: UIColor, radius: CGFloat, aspect: CGFloat, depth: CGFloat) {
        let ring = CombatStamp.ripple.sprite(color, diameter: radius * 2.4)
        ring.size.height *= aspect
        ring.position = p
        ring.zPosition = depth
        fx.addChild(ring)
        let expand = SKAction.scale(to: UIAccessibility.isReduceMotionEnabled ? 1.1 : 1.8, duration: 0.3)
        expand.timingMode = .easeOut
        ring.run(.sequence([.group([expand, .fadeOut(withDuration: 0.3)]), .removeFromParent()]))
    }
}
