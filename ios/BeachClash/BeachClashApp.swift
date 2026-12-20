import SwiftUI
import SpriteKit

@main
struct BeachClashApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var scene: SKScene = {
        #if targetEnvironment(simulator)
        if ProcessInfo.processInfo.arguments.contains("--record-beach-clash") || ProcessInfo.processInfo.arguments.contains("--compare-motion") {
            let game = GameScene(size: CGSize(width: W, height: H))
            game.scaleMode = .aspectFit
            return game
        }
        #endif
        let s = MenuScene(size: CGSize(width: 360, height: 760))
        s.scaleMode = .aspectFit
        return s
    }()

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.27, blue: 0.34).ignoresSafeArea()
            SpriteView(scene: scene)
        }
        .statusBarHidden(true)
    }
}
