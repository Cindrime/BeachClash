#!/bin/bash
# Verifiche Swift indipendenti da UIKit. Eseguire dalla radice del progetto.
set -euo pipefail
src=ios/BeachClash
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
compiler=(swiftc -module-cache-path "$work/modules" -swift-version 5)
swiftc -frontend -parse "$src"/*.swift
"${compiler[@]}" "$src/BattleMotion.swift" "$src/StrikePose.swift" Tests/StrikeTests.swift Tests/main.swift -o "$work/motion"
"$work/motion"

# Sostituisce solo il contenitore del percorso con il test pari/dispari
# per bordi ortogonali. I tre metodi di gioco vengono letti dai sorgenti.
{
cat <<'EOF'
import Foundation
struct CardDef { let isSpell: Bool }
struct Entity { let team = 1, isTower = true, isKing = false, dead = false; let pos: CGPoint }
class CGPath {
 var points: [CGPoint] = []
 func contains(_ p: CGPoint) -> Bool {
  var inside = false
  var previous = points.last!
  for point in points {
    if (point.y > p.y) != (previous.y > p.y) && point.x > p.x {inside.toggle()}
    previous = point
  }
  return inside
 }
}
class CGMutablePath: CGPath {
 func move(to p: CGPoint) { points = [p] }
 func addLine(to p: CGPoint) { points.append(p) }
 func closeSubpath() {}
 func addRect(_ r: CGRect) {points = [r.origin,CGPoint(x:r.minX,y:r.maxY),CGPoint(x:r.maxX,y:r.maxY),CGPoint(x:r.maxX,y:r.minY)]}
}
var riverHalf: CGFloat = 15
var entities: [Entity] = []
EOF
sed -n '/^let W: /,/^let bridgeXs: /p' "$src/Models.swift"
sed -n '/^    func illegalRiver(/,/^    }/p; /^    func validDeploy(/,/^    }/p' "$src/GameScene.swift"
sed -n '/^    func deploymentArea(/,/^    }/p' "$src/BattleHUD.swift"
cat <<'EOF'
var count = 0
for tide in [15,24] {
 riverHalf = CGFloat(tide)
 for mask in 0..<4 {
  entities = []
  for i in 0..<2 where (mask & (1 << i)) != 0 {entities.append(Entity(pos: CGPoint(x:bridgeXs[i],y:640)))}
  for spell in [true,false] {
   let card = CardDef(isSpell:spell)
   let path = deploymentArea(card)
   for x in 0..<360 {
    for y in 120..<760 {
      let p = CGPoint(x: CGFloat(x)+0.5,y: CGFloat(y)+0.5)
      precondition(validDeploy(card,p) == path.contains(p))
      count += 1
    }
   }
  }
 }
}
print(count,"passed")
EOF
} > "$work/geometry.swift"
"${compiler[@]}" -O "$work/geometry.swift" -o "$work/geometry"
"$work/geometry"

# Nessun accesso alla rete. Conta le ricerche delle immagini opzionali.
{
cat <<'EOF'
import Foundation
class UIImage {
    init() {}
    init?(named: String) { return nil }
    init?(contentsOfFile: String) { return nil }
}
class SKTexture { init(image: UIImage) {} }
enum Content {
    static var requests = 0
    static var downloaded = false
    static func image(_ name: String) -> UIImage? {
        requests += 1
        return downloaded ? UIImage() : nil
    }
}
enum Sprites {
EOF
sed -n '/^    static var rigSources:/p; /^    static var cache:/p; /^    private static var unavailable/p; /^    static func external(/,/^    }/p; /^    static func clearExternal(/,/^    }/p' "$src/Sprites.swift"
cat <<'EOF'
}
let key = "test_missing_w0"
for _ in 0..<100 { precondition(Sprites.external(key) == nil) }
precondition(Content.requests == 1)
Content.downloaded = true
Sprites.clearExternal()
let frame = Sprites.external(key)
precondition(frame != nil && Sprites.external(key) === frame && Content.requests == 2)
Content.downloaded = false
Sprites.clearExternal()
precondition(Sprites.external(key) == nil && Content.requests == 3)
print("OK cache")
EOF
} > "$work/cache.swift"
"${compiler[@]}" "$work/cache.swift" -o "$work/cache"
"$work/cache"
