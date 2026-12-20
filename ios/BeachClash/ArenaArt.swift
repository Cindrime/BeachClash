import SpriteKit
import UIKit

/// Texture in coordinate UIKit (origine in alto). Nessun filtro sul framebuffer.
enum ArenaArt {
    // Il fondale resta fermo. Solo la luce si sposta, senza saturare tutto il fiume.
    private static func lagoon() -> SKTexture {
        Sprites.make("lagoon", CGSize(width: 4, height: 28)) { g, s in
            let colors = [
                UIColor(red: 0.63, green: 0.97, blue: 0.86, alpha: 1),
                UIColor(red: 0.09, green: 0.78, blue: 0.80, alpha: 1),
                UIColor(red: 0.03, green: 0.49, blue: 0.72, alpha: 1),
                UIColor(red: 0.08, green: 0.73, blue: 0.81, alpha: 1),
                UIColor(red: 0.53, green: 0.94, blue: 0.90, alpha: 1)
            ]
            if let gr = Sprites.gradient(colors, [0, 0.21, 0.56, 0.83, 1]) {
                g.drawLinearGradient(gr, start: .zero, end: CGPoint(x: 0, y: s.height), options: [])
            }
        }
    }

    /// Due copie dello stesso reticolo deformato. I vertici sono condivisi fra le celle.
    private static func caustics() -> SKTexture {
        Sprites.make("lagoon-caustics", CGSize(width: W * 2, height: 26)) { g, _ in
            func vertex(_ i: Int, _ j: Int) -> CGPoint {
                let t = CGFloat(i) * .pi / 8
                let v = CGFloat(j)
                let x = CGFloat(i) * W / 16 + 7 * sin(t * 3 + v * 2.4)
                let y = 7 * v + 2.7 * cos(t * 5 + v * 1.8)
                return CGPoint(x: x, y: y)
            }
            g.setLineJoin(.round)
            for i in -1...32 {
                for j in -1...4 {
                    let p = CGMutablePath()
                    p.move(to: vertex(i, j + 1))
                    p.addLine(to: vertex(i, j))
                    p.addLine(to: vertex(i + 1, j))
                    let intensity = CGFloat((i + 16 + j * 2 + 8) % 4) * 0.046
                    g.addPath(p)
                    g.setLineWidth(0.65 + intensity * 3)
                    g.setStrokeColor(UIColor(white: 1, alpha: 0.075 + intensity).cgColor)
                    g.strokePath()
                }
            }
        }
    }

    private static func foam() -> SKTexture {
        Sprites.make("lagoon-foam", CGSize(width: W + 32, height: 14)) { g, s in
            func crest(_ x: CGFloat) -> CGFloat {
                6 + sin(x * 0.18) + 0.62 * cos(x * 0.43) + 0.43 * sin(x * 0.73)
            }
            let line = CGMutablePath()
            line.move(to: CGPoint(x: 0, y: crest(0)))
            for x in stride(from: CGFloat(1), through: s.width, by: 1) {
                line.addLine(to: CGPoint(x: x, y: crest(x)))
            }
            for (width, alpha) in [(7, 0.15), (3.7, 0.3), (1.7, 0.94)] as [(CGFloat, CGFloat)] {
                g.addPath(line)
                g.setStrokeColor(UIColor(white: 1, alpha: alpha).cgColor)
                g.setLineWidth(width)
                g.strokePath()
            }
            g.setFillColor(UIColor(white: 1, alpha: 0.72).cgColor)
            for i in 0..<90 {
                let x = CGFloat(i * 83 % Int(s.width))
                let y = crest(x) + 1.5 + CGFloat(i * 13 % 9) * 0.54
                let r = 0.52 + CGFloat(i % 5) * 0.28
                g.fillEllipse(in: CGRect(x: x, y: y, width: r * 1.5, height: r))
            }
        }
    }

    static func addRiver(to arena: SKNode) {
        let center = CGPoint(x: W / 2, y: riverY)
        let base = SKSpriteNode(texture: lagoon(), size: CGSize(width: W, height: 28))
        base.position = center
        base.zPosition = 1
        arena.addChild(base)

        let reduced = UIAccessibility.isReduceMotionEnabled
        for direction in [-1, 1] as [CGFloat] {
            let duration: TimeInterval = direction > 0 ? 17 : 11
            let light = SKSpriteNode(texture: caustics())
            light.position = CGPoint(x: direction > 0 ? 0 : W, y: riverY)
            light.yScale = direction
            light.alpha = direction > 0 ? 0.65 : 1
            light.blendMode = .add
            light.zPosition = 1.1
            arena.addChild(light)
            if !reduced {
                light.run(.repeatForever(.sequence([
                    .moveBy(x: W * direction, y: 0, duration: duration),
                    .move(to: light.position, duration: 0)
                ])))
            }

            let shore = SKSpriteNode(texture: foam())
            shore.position = CGPoint(x: center.x, y: riverY + direction * 13)
            shore.yScale = direction
            shore.xScale = direction
            shore.zPosition = 2
            arena.addChild(shore)
            if !reduced {
                let advance = SKAction.moveBy(x: direction * 10, y: direction * 1.6, duration: duration / 9)
                let retreat = advance.reversed()
                advance.timingMode = .easeInEaseOut
                retreat.timingMode = .easeInEaseOut
                shore.run(.repeatForever(.sequence([advance, retreat])))
            }
        }
    }

    /// Bordo in ombra e luce radente sul lato del sole, dietro le unità.
    static func addLight(to arena: SKNode) {
        let texture = Sprites.make("beach-daylight", CGSize(width: 96, height: 170)) { g, s in
            let shade = UIColor(red: 0.13, green: 0.09, blue: 0.29, alpha: 1)
            let gold = UIColor(red: 1, green: 0.94, blue: 0.58, alpha: 1)
            if let gr = Sprites.gradient([shade.withAlphaComponent(0.23), shade.withAlphaComponent(0),
                                          shade.withAlphaComponent(0), shade.withAlphaComponent(0.29)], [0, 0.21, 0.77, 1]) {
                g.drawLinearGradient(gr, start: .zero, end: CGPoint(x: s.width, y: 0), options: [])
            }
            if let gr = Sprites.gradient([gold.withAlphaComponent(0.28), gold.withAlphaComponent(0),
                                          shade.withAlphaComponent(0), shade.withAlphaComponent(0.12)], [0, 0.4, 0.62, 1]) {
                g.drawLinearGradient(gr, start: .zero, end: CGPoint(x: s.width, y: s.height), options: [])
            }
        }
        let light = SKSpriteNode(texture: texture, size: CGSize(width: W, height: H - arenaBottom))
        light.position = CGPoint(x: W / 2, y: arenaBottom + (H - arenaBottom) / 2)
        light.zPosition = 6
        arena.addChild(light)
    }

    /// Una sola texture e un numero fisso di luccichii, sempre fra i ponti.
    static func addGlints(to arena: SKNode) {
        let glint = Sprites.make("lagoon-glint", CGSize(width: 18, height: 8)) { g, _ in
            let center = CGPoint(x: 9, y: 4)
            if let gr = Sprites.gradient([UIColor.white, UIColor(white: 1, alpha: 0)], [0, 1]) {
                g.drawRadialGradient(gr, startCenter: center, startRadius: 0, endCenter: center, endRadius: 4, options: [])
            }
            g.setFillColor(UIColor.white.cgColor)
            g.fillEllipse(in: CGRect(x: 1, y: 3.5, width: 16, height: 1))
            g.fillEllipse(in: CGRect(x: 8.5, y: 1, width: 1, height: 6))
        }
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let edges = [CGFloat.zero] + bridgeXs.flatMap { [$0 - 30, $0 + 30] } + [W]
        for k in stride(from: 0, to: edges.count, by: 2) {
            let span = edges[k + 1] - edges[k]
            let count = max(1, Int(span / 32))
            for i in 0..<count {
                let star = SKSpriteNode(texture: glint)
                let x = edges[k] + span * (CGFloat(i) + 0.5) / CGFloat(count)
                star.position = CGPoint(x: x, y: riverY + CGFloat((k * 5 + i * 7) % 15) - 7)
                star.zPosition = 2.5
                star.alpha = 0
                star.blendMode = .add
                arena.addChild(star)
                star.run(.repeatForever(.sequence([
                    .wait(forDuration: 1.5, withRange: 2.4),
                    .group([.fadeIn(withDuration: 0.25), .scale(to: 1, duration: 0.25)]),
                    .group([.fadeOut(withDuration: 0.52), .scale(to: 0.25, duration: 0.52)])
                ])))
            }
        }
    }
}

extension ArenaArt {
    static func mist() -> SKTexture {
        Sprites.make("weather-mist", CGSize(width: 128, height: 64)) { g, _ in
            let ice = UIColor(red: 0.89, green: 0.97, blue: 1, alpha: 1)
            guard let gradient = Sprites.gradient([ice.withAlphaComponent(0.82), ice.withAlphaComponent(0.38),
                                                   ice.withAlphaComponent(0)], [0, 0.6, 1]) else { return }
            g.scaleBy(x: 1, y: 0.56)
            for i in 0..<5 {
                let center = CGPoint(x: 26 + CGFloat(i) * 19, y: 54 + CGFloat(i * 19 % 23) - 8)
                g.drawRadialGradient(gradient, startCenter: center, startRadius: 0,
                                     endCenter: center, endRadius: i == 2 ? 43 : 26, options: [])
            }
        }
    }

    static func gust() -> SKTexture {
        Sprites.make("weather-gust", CGSize(width: 72, height: 16)) { g, _ in
            g.setFillColor(UIColor.white.cgColor)
            for i in 0...1 {
                let y: CGFloat = i == 0 ? 6 : 12
                let x: CGFloat = i == 0 ? 69 : 52
                g.move(to: CGPoint(x: CGFloat(i) * 18, y: y))
                g.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: 48, y: y - 7))
                g.addQuadCurve(to: CGPoint(x: x - 1, y: y + 2), control: CGPoint(x: x + 3, y: y + 2))
                g.addQuadCurve(to: CGPoint(x: CGFloat(i) * 18, y: y), control: CGPoint(x: 48, y: y - 4))
                g.fillPath()
            }
        }
    }
}
