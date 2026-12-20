import SpriteKit
import UIKit

/// Le due illustrazioni hanno sagome e articolazioni diverse.
/// Le coordinate dei ritagli sono espresse in uno spazio di disegno di 600 × 600.
final class CrabRig: TroopRig {
    private struct Piece {
        let pivot: CGPoint
        let bounds: CGRect
        let texture: SKTexture
    }

    private static var atlases: [Bool: [Piece]] = [:]
    private static func parts(_ image: UIImage, giant: Bool) -> [Piece] {
        if let result = atlases[giant] { return result }
        var paths: [CGPath] = []
        var pivots: [CGPoint] = []
        func part(_ x: CGFloat, _ y: CGFloat, _ outline: [CGFloat]) {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: outline[0], y: outline[1]))
            for i in stride(from: 2, to: outline.count, by: 2) {
                path.addLine(to: CGPoint(x: outline[i], y: outline[i + 1]))
            }
            path.closeSubpath()
            paths.append(path)
            pivots.append(CGPoint(x: x, y: y))
        }
        part(300, 300, [0,0, 600,0, 600,600, 0,600])
        // Due paia di zampe, poi una chela e il suo dito mobile per lato.
        if giant {
            part(68,456, [0,420, 73,426, 84,479, 71,528, 58,596, 0,596])
            part(96,507, [75,500, 101,484, 133,532, 123,569, 95,595, 60,595, 70,529])
            part(543,463, [523,420, 600,420, 600,593, 545,590, 538,526])
            part(517,519, [482,520, 525,487, 539,527, 547,593, 486,597])
            part(165,407, [70,444, 98,397, 131,368, 164,365, 219,389, 258,405, 304,446, 307,550, 274,592, 158,593, 117,547, 83,506])
            part(234,445, [259,405, 240,416, 212,450, 204,450, 210,477, 230,491, 262,515, 278,548, 309,547, 309,439])
            part(475,407, [380,484, 394,439, 432,402, 464,386, 513,382, 552,409, 572,477, 548,523, 520,567, 430,569, 426,527, 385,550])
            part(476,439, [379,443, 423,406, 467,399, 493,406, 508,428, 508,451, 491,470, 455,483, 430,508, 419,545, 374,547])
        } else {
            part(145,477, [0,420, 132,437, 162,457, 124,495, 105,523, 71,579, 0,578])
            part(190,486, [121,481, 148,457, 189,465, 234,471, 253,488, 241,527, 257,586, 92,587, 109,514])
            part(416,481, [406,466, 435,449, 505,436, 518,575, 464,575, 435,522, 410,498])
            part(385,495, [335,511, 361,497, 399,471, 428,481, 439,514, 453,588, 330,588])
            part(181,430, [0,137, 226,138, 225,355, 167,390, 169,405, 196,416, 206,431, 194,454, 165,451, 101,428, 0,380])
            part(157,309, [135,278, 158,287, 167,320, 178,339, 214,318, 223,253, 190,199, 157,224])
            part(430,424, [403,142, 600,145, 600,431, 455,445, 418,448, 412,410, 438,393, 394,350])
            part(457,307, [490,277, 470,288, 457,325, 437,340, 403,321, 390,257, 414,207, 450,224])
        }
        let cell: CGFloat = giant ? 226 : 144
        let scale = (cell - 4) / 600
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let canvas = CGRect(x: 0, y: 0, width: 600, height: 600)
        let atlas = UIGraphicsImageRenderer(size: CGSize(width: cell * 3, height: cell * 3), format: format)
        let result = atlas.image { ctx in
            let g = ctx.cgContext
            for i in paths.indices {
                g.saveGState()
                g.translateBy(x: CGFloat(i % 3) * cell + 2, y: CGFloat(i / 3) * cell + 2)
                g.scaleBy(x: scale, y: scale)
                g.addPath(paths[i])
                g.clip()
                image.draw(in: canvas)
                // Nasconde le parti mobili nel livello d'origine.
                var cuts: [Int] = []
                if i == 0 { cuts = [1,2,3,4,5,6,7,8] }
                if i == 5 || i == 7 { cuts = [i + 1] }
                if giant && (1...4).contains(i) { cuts = i < 3 ? [5,6] : [7,8] }
                g.setBlendMode(.clear)
                for cut in cuts { g.addPath(paths[cut]); g.fillPath() }
                // Giunti nascosti sotto il carapace. Coprono l'area disocclusa durante la presa.
                g.setBlendMode(.destinationOver)
                g.setFillColor(UIColor(red: 0.53, green: 0.08, blue: 0.03, alpha: 1).cgColor)
                if i == 0 {
                    if giant {
                        g.fillEllipse(in: CGRect(x: 82, y: 356, width: 436, height: 148))
                    } else {
                        g.fillEllipse(in: CGRect(x: 163, y: 385, width: 258, height: 132))
                    }
                } else if i == 5 || i == 7 {
                    let p = pivots[i + 1]
                    let radius: CGFloat = giant ? 41 : 31
                    g.fillEllipse(in: CGRect(x: p.x - radius, y: p.y - radius, width: radius * 2, height: radius * 2))
                }
                g.restoreGState()
            }
        }
        let texture = SKTexture(image: result)
        var pieces: [Piece] = []
        let side: CGFloat = cell * 3
        let ratio: CGFloat = scale / side
        for i in paths.indices {
            let bounds: CGRect = paths[i].boundingBoxOfPath
            let column: CGFloat = CGFloat(i % 3) * cell + 2
            let row: CGFloat = CGFloat(i / 3) * cell + 2
            let left: CGFloat = column / side + bounds.minX * ratio
            let bottom: CGFloat = 1 - row / side - bounds.maxY * ratio
            let rect = CGRect(x: left, y: bottom, width: bounds.width * ratio, height: bounds.height * ratio)
            let slice = SKTexture(rect: rect, in: texture)
            pieces.append(Piece(pivot: pivots[i], bounds: bounds, texture: slice))
        }
        atlases[giant] = pieces
        return pieces
    }

    private let nodes: [SKSpriteNode]
    private weak var body: SKSpriteNode?
    private let giant: Bool

    init(sprite: SKSpriteNode, image: UIImage, giant: Bool) {
        self.giant = giant
        body = sprite
        let pieces = Self.parts(image, giant: giant)
        var layers: [SKSpriteNode] = []
        let scale = sprite.size.width / 600
        for (i, piece) in pieces.enumerated() {
            let p = piece.pivot
            let rect = piece.bounds
            let layer = SKSpriteNode(texture: piece.texture)
            layer.size = CGSize(width: rect.width * scale, height: rect.height * scale)
            layer.anchorPoint = CGPoint(x: (p.x - rect.minX) / rect.width, y: (rect.maxY - p.y) / rect.height)
            let movable = i == 6 || i == 8
            let origin = movable ? pieces[i - 1].pivot : pieces[0].pivot
            layer.position = CGPoint(x: (p.x - origin.x) * scale, y: (origin.y - p.y) * scale)
            layer.zPosition = i == 0 ? 0 : (i < 5 ? -0.02 : 0.02)
            if movable { layers[i - 1].addChild(layer) } else { sprite.addChild(layer) }
            layers.append(layer)
        }
        nodes = layers
        sprite.texture = nil
        sprite.size = .zero
    }

    func pose(phase: CGFloat, energy: CGFloat, windup: CGFloat, strike: CGFloat, recovery: CGFloat) {
        if let sprite = body, sprite.colorBlendFactor > 0 || nodes[0].colorBlendFactor > 0 {
            for layer in nodes {
                layer.color = sprite.color
                layer.colorBlendFactor = sprite.colorBlendFactor
            }
        }
        let wave = sin(phase) * energy
        let lift = cos(phase) * energy
        let travel: CGFloat = giant ? 0.24 : 0.34
        for i in 1...4 {
            let direction: CGFloat = (i == 1 || i == 4) ? 1 : -1
            nodes[i].zRotation = direction * wave * travel
            nodes[i].yScale = 1 - max(0, direction * lift) * 0.22
        }
        let mirror: CGFloat = giant ? 1 : -1
        for i in [5,7] {
            let sign: CGFloat = i == 5 ? 1 : -1
            let pinch = 0.39 * strike - 0.18 * windup - 0.06 * recovery
            let reach = 0.29 * strike - 0.15 * windup - 0.045 * recovery
            nodes[i].zRotation = mirror * sign * reach + wave * 0.092
            nodes[i].setScale(1 + 0.13 * strike - 0.055 * windup)
            nodes[i + 1].zRotation = -mirror * sign * pinch + lift * 0.065
        }
    }
}
