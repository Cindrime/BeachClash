import SpriteKit
import UIKit

extension Sprites {
    static func contactShadow() -> SKTexture {
        make("contact-shadow", CGSize(width: 48, height: 24)) { g, _ in
            let umber = UIColor(red: 0.19, green: 0.08, blue: 0.17, alpha: 1)
            g.scaleBy(x: 1, y: 0.5)
            let colors = [CGFloat(0.56), 0.41, 0.17, 0].map { umber.withAlphaComponent($0) }
            if let shade = gradient(colors, [0, 0.38, 0.73, 1]) {
                let center = CGPoint(x: 24, y: 24)
                g.drawRadialGradient(shade, startCenter: center, startRadius: 0,
                                     endCenter: center, endRadius: 24, options: [])
            }
        }
    }

    /// Bordo doppio su sabbia e acqua. Uno o due intarsi distinguono i lati anche senza colore.
    static func teamBase(_ team: Int) -> SKTexture {
        make("team-base-\(team)", CGSize(width: 48, height: 24)) { g, _ in
            let color = teamColors[team]
            let rim = CGRect(x: 2.5, y: 2.5, width: 43, height: 19)
            g.setFillColor(color.withAlphaComponent(0.26).cgColor)
            g.fillEllipse(in: rim)
            g.setLineWidth(4.5)
            g.setStrokeColor(ink.withAlphaComponent(0.82).cgColor)
            g.strokeEllipse(in: rim)
            g.setLineWidth(3)
            g.setStrokeColor(color.cgColor)
            g.strokeEllipse(in: rim)
            g.setLineWidth(1)
            g.setStrokeColor(color.mixed(with: .white, 0.72).cgColor)
            g.strokeEllipse(in: rim.insetBy(dx: 1, dy: 1))
            g.setFillColor(UIColor.white.cgColor)
            let marks: [CGFloat] = team == 0 ? [24] : [19, 29]
            for x in marks {
                g.move(to: CGPoint(x: x - 3.5, y: 20))
                g.addLine(to: CGPoint(x: x, y: 23.8))
                g.addLine(to: CGPoint(x: x + 3.5, y: 20))
                g.fillPath()
            }
        }
    }
}
