import SpriteKit
import UIKit

extension Sprites {
    // Un'unica texture per i tre pannelli smaltati e i sei incavi delle corone.
    static func scoreboard() -> SKTexture {
        make("scoreboard", CGSize(width: W, height: 32)) { g, _ in
            let navy = UIColor(red: 0.035, green: 0.11, blue: 0.21, alpha: 1)
            for team in 0...2 {
                let box = team == 2 ? CGRect(x: 138, y: 1, width: 84, height: 30)
                    : CGRect(x: team == 0 ? 6 : 225, y: 3, width: 129, height: 26)
                let edge = team == 2 ? UIColor(red: 1, green: 0.83, blue: 0.44, alpha: 1)
                    : teamColors[team].mixed(with: .white, 0.35)
                let path = roundRect(box, 12)
                g.saveGState()
                g.addPath(path)
                g.clip()
                if let gradient = gradient([navy.mixed(with: edge, 0.3), navy, navy.mixed(with: edge, 0.12)], [0, 0.6, 1]) {
                    g.drawLinearGradient(gradient, start: CGPoint(x: 0, y: box.minY),
                                         end: CGPoint(x: 0, y: box.maxY), options: [])
                }
                g.restoreGState()
                g.addPath(path)
                g.setStrokeColor(edge.cgColor)
                g.setLineWidth(1.5)
                g.strokePath()
                guard team < 2 else { continue }
                for k in 0..<3 {
                    g.setFillColor(UIColor(white: 0, alpha: 0.32).cgColor)
                    g.fillEllipse(in: CGRect(x: crownX(team, k) - 9, y: 7, width: 18, height: 18))
                }
            }
        }
    }

    static func crownX(_ team: Int, _ k: Int) -> CGFloat {
        (team == 0 ? 72 : 240) + CGFloat(k) * 21
    }
}

extension GameScene {
    // Limiti geometrici del campo. Ogni corsia si apre solo dopo la caduta
    // della sua torre; il rettangolo sull'acqua segue la larghezza del passaggio.
    func deploymentArea(_ c: CardDef) -> CGPath {
        let path = CGMutablePath()
        let bottom = arenaBottom + 8
        if c.isSpell {
            path.addRect(CGRect(x: 6, y: bottom, width: W - 12, height: H - 40 - bottom))
            return path
        }
        let edge = riverY - max(20, riverHalf + 2)
        path.move(to: CGPoint(x: 6, y: bottom))
        path.addLine(to: CGPoint(x: 6, y: edge))
        for (i, bridge) in bridgeXs.enumerated() {
            let left: CGFloat = i == 0 ? 6 : W / 2
            let right = i == 0 ? W / 2 : W - 6
            if validDeploy(c, CGPoint(x: bridge, y: riverY + 120)) {
                let near = riverY - riverHalf, far = riverY + riverHalf
                for point in [
                    CGPoint(x: left, y: near), CGPoint(x: bridge - 17, y: near),
                    CGPoint(x: bridge - 17, y: far), CGPoint(x: left, y: far),
                    CGPoint(x: left, y: riverY + 120), CGPoint(x: right, y: riverY + 120),
                    CGPoint(x: right, y: far), CGPoint(x: bridge + 17, y: far),
                    CGPoint(x: bridge + 17, y: near), CGPoint(x: right, y: near)
                ] { path.addLine(to: point) }
            }
            path.addLine(to: CGPoint(x: right, y: edge))
        }
        path.addLine(to: CGPoint(x: W - 6, y: bottom))
        path.closeSubpath()
        return path
    }

    func updateAim(_ c: CardDef) {
        guard let g = ghost, !g.isHidden, let ring = rangeRing else { return }
        let valid = validDeploy(c, g.position)
        let missing = max(0, c.cost - Int(elixir[0]))
        let status = !valid ? "Zona vietata" : (missing > 0 ? "−\(missing) ghiacc." : "Schiera")
        guard ring.name != status else { return }
        ring.name = status
        let color = !valid ? UIColor(red: 1, green: 0.36, blue: 0.31, alpha: 1)
            : missing > 0 ? UIColor(red: 1, green: 0.76, blue: 0.23, alpha: 1)
            : UIColor(red: 0.28, green: 1, blue: 0.84, alpha: 1)
        ring.strokeColor = color
        ring.fillColor = color.withAlphaComponent(0.13)
        if let badge = g.childNode(withName: "aim") as? SKShapeNode {
            badge.strokeColor = color
            let text = badge.children.first as? SKLabelNode
            text?.text = status
            text?.fontColor = color
        }
        Art.sprite(of: g)?.alpha = valid && missing == 0 ? 0.95 : 0.48
    }
}
