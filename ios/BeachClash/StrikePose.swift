import Foundation

/// Posa visiva in tempo di gioco. Non imposta danni, velocità o tempi di ricarica.
struct StrikePose {
    enum Style: CaseIterable {
        case heavy, light, ranged, flying, rider, beam
    }

    let windup, strike, recovery: CGFloat
    let lean, stretch, reach, lift: CGFloat

    /// Secondi dall'inizio del gesto. Il contatto breve resta visibile a 30 Hz.
    private typealias Timing = (load: CGFloat, impact: CGFloat, hold: CGFloat, recoil: CGFloat, end: CGFloat)

    private static func timing(_ style: Style) -> Timing {
        switch style {
        case .heavy:  return (0.036, 0.080, 0.128, 0.29, 0.48)
        case .light:  return (0.028, 0.069, 0.098, 0.233, 0.358)
        case .flying: return (0.026, 0.069, 0.104, 0.22, 0.39)
        case .rider:  return (0.032, 0.080, 0.123, 0.27, 0.44)
        // Il lancio e i raggi seguono i ritardi già usati da GameScene.attack.
        case .ranged: return (0.095, 0.170, 0.205, 0.32, 0.48)
        case .beam:   return (0.040, 0.100, 0.137, 0.21, 0.32)
        }
    }

    static func preparationWindow(_ style: Style) -> CGFloat {
        switch style {
        case .light: return 0.175
        case .heavy: return 0.19
        default: return 0.13
        }
    }

    /// Per il pugno leggero, 70 ms di carica e 105 ms di estensione prima del danno.
    /// Gli ultimi 6 ms completano il gesto fino alla piena estensione.
    static func preparationTime(_ style: Style, fraction: CGFloat) -> CGFloat {
        let c = timing(style)
        let t = min(1, max(0, fraction))
        let pivot: CGFloat = style == .light ? 0.40 : 0.61
        if t <= pivot { return c.load * (t / pivot) }
        let release = (t - pivot) / (1 - pivot)
        let tail: CGFloat = style == .light ? 0.006 : 0.017
        return c.load + (c.impact - tail - c.load) * release
    }

    static func duration(_ style: Style) -> CGFloat { timing(style).end }

    init(style: Style, elapsed: CGFloat) {
        let c = Self.timing(style)
        func ease(_ from: CGFloat, _ to: CGFloat) -> CGFloat {
            let t = min(1, max(0, (elapsed - from) / (to - from)))
            return t * t * (3 - 2 * t)
        }

        // Tre pesi con tangenti nulle al cambio di posa, condivisi da corpo e arti.
        let fire = ease(c.load, c.impact)
        let release = ease(c.hold, c.recoil)
        let w = ease(0, c.load) - fire
        let s = fire - release
        let r = release - ease(c.recoil, c.end)
        windup = w
        strike = s
        recovery = r

        // Inclinazione oraria a destra, distanze in raggi lungo il bersaglio e in verticale.
        switch style {
        case .heavy:
            lean = -0.10*w + 0.21*s - 0.035*r
            stretch = 1 - 0.12*w + 0.08*s - 0.056*r
            reach = -0.12*w + 0.59*s - 0.06*r
            lift = 0.13*s
        case .light:
            lean = -0.075*w + 0.17*s - 0.046*r
            stretch = 1 - 0.075*w + 0.065*s - 0.033*r
            reach = -0.09*w + 0.47*s - 0.042*r
            lift = 0.14*s
        case .ranged:
            lean = -0.21*w + 0.24*s - 0.055*r
            stretch = 1 - 0.085*w + 0.10*s - 0.045*r
            reach = -0.18*w + 0.23*s - 0.05*r
            lift = 0.23*s
        case .flying:
            lean = -0.09*w + 0.26*s - 0.11*r
            stretch = 1 - 0.03*w + 0.045*s
            reach = -0.04*w + 0.66*s - 0.12*r
            lift = 0.18*w - 0.31*s + 0.29*r
        case .rider:
            lean = -0.14*w + 0.12*s - 0.09*r
            stretch = 1 - 0.035*w + 0.025*s
            reach = -0.08*w + 0.73*s - 0.07*r
            lift = 0.08*w + 0.15*s + 0.22*r
        case .beam:
            lean = -0.045*w + 0.11*s - 0.09*r
            stretch = 1 - 0.06*w + 0.04*s
            reach = -0.06*w + 0.12*s - 0.14*r
            lift = 0.046*r
        }
    }
}
