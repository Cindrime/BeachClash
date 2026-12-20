import SpriteKit
import UIKit

/// Solo per il disegno incluso di Bagnino. Coordinate del modello in una tavola
/// di 900×900, asse Y in basso. L'atlante viene ritagliato una volta a 1:3.
final class LifeguardRig: TroopRig {
    private enum Part: Int, CaseIterable {
        case buoy, farLeg, farFoot, nearLeg, nearFoot, shirt, head, arm, fist

        // Arti accoppiati nella stessa cella dell'atlante, senza aumentare la memoria.
        var cell: CGRect {
            switch self {
            case .buoy:     return CGRect(x: 0, y: 0, width: 486, height: 450)
            case .shirt:    return CGRect(x: 486, y: 0, width: 486, height: 450)
            case .head:     return CGRect(x: 972, y: 0, width: 486, height: 450)
            case .farLeg:   return CGRect(x: 0, y: 450, width: 486, height: 243)
            case .farFoot:  return CGRect(x: 0, y: 693, width: 486, height: 207)
            case .nearLeg:  return CGRect(x: 486, y: 450, width: 486, height: 243)
            case .nearFoot: return CGRect(x: 486, y: 693, width: 486, height: 207)
            case .arm:      return CGRect(x: 972, y: 450, width: 228, height: 450)
            case .fist:     return CGRect(x: 1200, y: 450, width: 258, height: 450)
            }
        }

        // Origine del ritaglio e fulcro dell'articolazione nell'illustrazione.
        var layout: (CGFloat, CGFloat, CGFloat, CGFloat) {
            switch self {
            case .buoy:    return (390, 310, 505, 388)
            case .farLeg:  return (355, 585, 490, 644)
            case .farFoot: return (355, 720, 483, 775)
            case .nearLeg: return (110, 585, 350, 638)
            case .nearFoot:return (110, 720, 291, 781)
            case .shirt:   return (190, 280, 425, 569)
            case .head:    return (165, 0, 398, 314)
            case .arm:     return (156, 265, 305, 390)
            case .fist:    return (156, 265, 235, 482)
            }
        }

        // I tagli passano sotto gli orli o lungo il contorno scuro.
        var outline: [CGFloat] {
            switch self {
            case .buoy:
                return [514,350, 580,312, 755,405, 762,738, 534,742, 537,684,
                        530,586, 520,505, 538,447, 534,393]
            case .farLeg:
                return [448,699, 535,694, 535,720, 550,775, 506,792, 420,795, 406,749]
            case .farFoot:
                return [432,755, 541,755, 650,799, 658,880, 402,884]
            case .nearLeg:
                return [295,663, 396,687, 381,720, 342,801, 244,801, 248,712]
            case .nearFoot:
                return [254,763, 343,763, 366,898, 168,898, 143,804]
            case .shirt:
                return [312,310, 423,310, 503,345, 525,357, 548,414, 541,460,
                        528,505, 533,582, 556,699, 503,708, 447,708, 422,702,
                        387,704, 338,689, 291,678, 268,674, 304,607, 354,599,
                        398,571, 397,524, 350,505, 302,450, 289,386]
            case .head:
                return [172,0, 643,0, 637,321, 481,341, 427,338, 370,321,
                        334,301, 331,316, 172,316]
            case .arm:
                return [163,405, 210,349, 294,318, 321,331, 340,346, 355,377,
                        355,420, 334,451, 294,476, 250,525, 187,519, 163,485]
            case .fist:
                return [165,482, 202,449, 251,453, 285,472, 312,494, 336,512, 363,509,
                        386,520, 398,536, 394,560, 383,582, 355,606, 333,618,
                        298,612, 227,586, 165,531]
            }
        }
    }

    private static var atlas: [Part: SKTexture] = [:]
    private static func prepare(_ image: UIImage) {
        guard atlas.isEmpty else { return }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let canvas = UIGraphicsImageRenderer(size: CGSize(width: 486, height: 300), format: format)
        let baked = canvas.image { renderer in
            let g = renderer.cgContext
            g.scaleBy(x: 1 / 3, y: 1 / 3)
            for part in Part.allCases {
                let (x, y, _, _) = part.layout
                let cell = part.cell
                g.saveGState()
                g.translateBy(x: cell.minX - x, y: cell.minY - y)
                g.clip(to: CGRect(x: x, y: y, width: cell.width, height: cell.height))
                // Colori di raccordo nelle parti nascoste dal pugno e dai pantaloncini.
                if part == .buoy {
                    // L'avambraccio lontano coperto dalla ciambella.
                    g.setFillColor(UIColor(red: 0.63, green: 0.23, blue: 0.09, alpha: 1).cgColor)
                    g.fillEllipse(in: CGRect(x: 435, y: 370, width: 140, height: 155))
                } else if part == .shirt {
                    g.setFillColor(UIColor(red: 0.25, green: 0.06, blue: 0.07, alpha: 1).cgColor)
                    g.fillEllipse(in: CGRect(x: 286, y: 333, width: 204, height: 314))
                    g.setFillColor(UIColor(red: 0.74, green: 0.05, blue: 0.09, alpha: 1).cgColor)
                    g.fillEllipse(in: CGRect(x: 289, y: 336, width: 197, height: 304))
                    g.setFillColor(UIColor(red: 0.19, green: 0.09, blue: 0.10, alpha: 1).cgColor)
                    g.fill(CGRect(x: 299, y: 547, width: 100, height: 24))
                } else if part == .nearLeg || part == .farLeg {
                    let rect = part == .nearLeg ? CGRect(x: 299, y: 615, width: 90, height: 117)
                                                : CGRect(x: 447, y: 621, width: 84, height: 120)
                    g.setFillColor(UIColor(red: 0.72, green: 0.30, blue: 0.13, alpha: 1).cgColor)
                    g.fillEllipse(in: rect)
                }
                if part == .arm {
                    g.setFillColor(UIColor(red: 0.94, green: 0.49, blue: 0.25, alpha: 1).cgColor)
                    g.fillEllipse(in: CGRect(x: 255, y: 337, width: 116, height: 122))
                }
                if part == .arm || part == .fist {
                    g.setFillColor(UIColor(red: 0.88, green: 0.43, blue: 0.20, alpha: 1).cgColor)
                    g.fillEllipse(in: CGRect(x: 182, y: 430, width: 106, height: 104))
                }
                let points = part.outline
                g.move(to: CGPoint(x: points[0], y: points[1]))
                for i in stride(from: 2, to: points.count, by: 2) {
                    g.addLine(to: CGPoint(x: points[i], y: points[i + 1]))
                }
                g.closePath()
                g.clip()
                image.draw(in: CGRect(x: 0, y: 0, width: 900, height: 900))
                g.restoreGState()
            }
        }
        let sheet = SKTexture(image: baked)
        for part in Part.allCases {
            let cell = part.cell
            let rect = CGRect(x: cell.minX / 1458, y: 1 - cell.maxY / 900,
                              width: cell.width / 1458, height: cell.height / 900)
            atlas[part] = SKTexture(rect: rect, in: sheet)
        }
    }

    private weak var root: SKSpriteNode?
    private let unit: CGFloat
    private let pieces: [SKSpriteNode]

    init(sprite: SKSpriteNode, image: UIImage) {
        Self.prepare(image)
        let scale = sprite.size.width / 900
        root = sprite
        unit = scale
        pieces = Part.allCases.map { part in
            let node = SKSpriteNode(texture: Self.atlas[part])
            let (x, y, px, py) = part.layout
            let cell = part.cell
            node.anchorPoint = CGPoint(x: (px - x) / cell.width, y: 1 - (py - y) / cell.height)
            node.size = CGSize(width: cell.width * scale, height: cell.height * scale)
            node.position = CGPoint(x: (px - 450) * scale, y: (450 - py) * scale)
            node.zPosition = CGFloat(part.rawValue) * 0.001 + (part == .arm || part == .fist ? 0.04 : 0)
            sprite.addChild(node)
            return node
        }
        sprite.texture = nil
        sprite.size = .zero
    }

    // Cinematica diretta: il punto di snodo segue il segmento prossimale,
    // ma la rotazione della mano o della suola rimane indipendente.
    private func joint(_ node: SKSpriteNode, _ dx: CGFloat, _ dy: CGFloat) -> CGPoint {
        let c = cos(node.zRotation), s = sin(node.zRotation)
        let x = dx * node.xScale * unit, y = dy * node.yScale * unit
        return CGPoint(x: node.position.x + x * c - y * s, y: node.position.y + x * s + y * c)
    }

    func pose(phase: CGFloat, energy: CGFloat, windup: CGFloat, strike: CGFloat, recovery: CGFloat) {
        let stride = sin(phase) * energy
        let swing = cos(phase)
        let lead = pieces[Part.nearLeg.rawValue]
        let rear = pieces[Part.farLeg.rawValue]
        let buoy = pieces[Part.buoy.rawValue]
        let arm = pieces[Part.arm.rawValue]
        let head = pieces[Part.head.rawValue]
        let chest = pieces[Part.shirt.rawValue]

        // Piede di ritorno sollevato, gamba in appoggio estesa.
        lead.zRotation = 0.22 * energy + 0.30 * stride - 0.14 * strike + 0.08 * windup
        rear.zRotation = -0.15 * energy - 0.27 * stride + 0.17 * strike
        let nearLift = BattleMotion.footLift(swing) * energy
        let farLift = BattleMotion.footLift(-swing) * energy
        lead.yScale = 1 - 0.19 * nearLift - 0.06 * windup
        rear.yScale = 1 - 0.17 * farLift - 0.08 * windup
        let nearFoot = pieces[Part.nearFoot.rawValue]
        let farFoot = pieces[Part.farFoot.rawValue]
        nearFoot.position = joint(lead, -59, -143)
        farFoot.position = joint(rear, -7, -131)
        nearFoot.zRotation = -0.18 * nearLift + 0.07 * stride
        farFoot.zRotation = -0.16 * farLift - 0.07 * stride
        let drive = strike - 0.45 * windup - 0.13 * recovery
        chest.zRotation = -0.055 * stride - 0.13 * drive
        head.position.x = (-52 + 14 * stride + 32 * drive) * unit
        head.zRotation = 0.042 * swing * energy - 0.12 * drive
        buoy.zRotation = 0.085 * stride + 0.11 * drive
        buoy.position.x = (55 + 6 * stride + 15 * drive) * unit
        arm.zRotation = -0.46 * stride - 0.47 * windup + 2.36 * strike - 0.14 * recovery
        arm.position.x = (-145 + 14 * stride + 119 * drive) * unit
        arm.position.y = (60 - 24 * windup + 16 * strike) * unit
        let fist = pieces[Part.fist.rawValue]
        fist.position = joint(arm, -70, -92)
        fist.zRotation = -0.18 * stride + 0.22 * windup + 0.87 * strike + 0.11 * recovery
        if let root = root {
            for piece in pieces where piece.colorBlendFactor != root.colorBlendFactor {
                piece.color = root.color
                piece.colorBlendFactor = root.colorBlendFactor
            }
        }
    }
}
