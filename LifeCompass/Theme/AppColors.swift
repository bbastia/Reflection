import SwiftUI
import UIKit

// Adaptive palette. Each token returns the warm-paper value in light mode
// and the Midnight Plush value in dark mode, so a single switch of the
// system colorScheme flips the entire app without touching call sites.
enum AppColors {
    // MARK: - Helpers
    private static func ui(_ r: Int, _ g: Int, _ b: Int, _ a: CGFloat = 1) -> UIColor {
        UIColor(red: CGFloat(r) / 255.0,
                green: CGFloat(g) / 255.0,
                blue: CGFloat(b) / 255.0,
                alpha: a)
    }

    private static func dyn(light: UIColor, dark: UIColor) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? dark : light
        })
    }

    // MARK: - Surfaces
    // Light = warm paper editorial. Dark = Midnight Plush ink-navy.
    static let bg = dyn(
        light: ui(0xEF, 0xEA, 0xE0),                  // #EFEAE0
        dark: ui(0x07, 0x09, 0x0F)                    // #07090F page
    )
    static let bgDeep = dyn(
        light: ui(0xE6, 0xDF, 0xD2),                  // #E6DFD2
        dark: ui(0x0B, 0x0E, 0x16)                    // #0B0E16 phone bg
    )
    static let paper = dyn(
        light: ui(0xFB, 0xF7, 0xEF),                  // #FBF7EF card
        dark: ui(0x14, 0x18, 0x21)                    // elevated surface
    )
    static let paperHi = dyn(
        light: ui(0xFF, 0xFC, 0xF6),                  // #FFFCF6 elevated
        dark: ui(0x1A, 0x1E, 0x29)                    // higher elevated
    )

    // MARK: - North interaction accents
    static let accent = dyn(
        light: ui(0x2F, 0x6F, 0xD8),
        dark: ui(0x6E, 0xA8, 0xFF)
    )
    static let accentSoft = dyn(
        light: ui(0x2F, 0x6F, 0xD8, 0.12),
        dark: ui(0x6E, 0xA8, 0xFF, 0.16)
    )
    static let onAccent = dyn(
        light: ui(0xFF, 0xFF, 0xFF),
        dark: ui(0x07, 0x0B, 0x14)
    )
    static let success = dyn(
        light: ui(0x2F, 0x7D, 0x5D),
        dark: ui(0x6E, 0xE7, 0xB0)
    )
    static let warning = dyn(
        light: ui(0x9A, 0x63, 0x22),
        dark: ui(0xFF, 0xC1, 0x78)
    )
    static let destructive = dyn(
        light: ui(0xB7, 0x4F, 0x45),
        dark: ui(0xFF, 0x9D, 0x8A)
    )

    // MARK: - Ink (text)
    static let ink = dyn(
        light: ui(0x1B, 0x18, 0x14),                  // #1B1814
        dark: ui(0xF5, 0xF7, 0xFF, 0.96)
    )
    static let ink2 = dyn(
        light: ui(0x5C, 0x54, 0x4A),                  // #5C544A
        dark: ui(0xE4, 0xE8, 0xF5, 0.66)
    )
    static let ink3 = dyn(
        light: ui(0x8E, 0x86, 0x7A),                  // #8E867A
        dark: ui(0xD0, 0xD6, 0xE8, 0.42)
    )
    static let line = dyn(
        light: ui(0x1B, 0x18, 0x14, 0.08),
        dark: ui(0xFF, 0xFF, 0xFF, 0.08)
    )
    static let lineSoft = dyn(
        light: ui(0x1B, 0x18, 0x14, 0.05),
        dark: ui(0xFF, 0xFF, 0xFF, 0.05)
    )

    // MARK: - Category accents
    // Light = desaturated editorial. Dark = luminous compass accents.
    static let health = dyn(
        light: ui(0xC7, 0x6B, 0x5C),                  // terracotta
        dark: ui(0xFF, 0x9D, 0x8A)                    // coral
    )
    static let healthSoft = dyn(
        light: ui(0xF1, 0xDC, 0xD3),
        dark: ui(0xFF, 0x9D, 0x8A, 0.16)
    )
    static let money = dyn(
        light: ui(0x6F, 0x8A, 0x5A),                  // sage
        dark: ui(0x6E, 0xE7, 0xB0)                    // mint
    )
    static let moneySoft = dyn(
        light: ui(0xDF, 0xE6, 0xD1),
        dark: ui(0x6E, 0xE7, 0xB0, 0.16)
    )
    static let mind = dyn(
        light: ui(0x7C, 0x7A, 0xB5),                  // lavender
        dark: ui(0xB6, 0xA8, 0xFF)                    // lilac
    )
    static let mindSoft = dyn(
        light: ui(0xDF, 0xDE, 0xEC),
        dark: ui(0xB6, 0xA8, 0xFF, 0.16)
    )
    static let growth = dyn(
        light: ui(0xB8, 0x88, 0x4E),                  // warm clay
        dark: ui(0xFF, 0xC1, 0x78)                    // amber
    )
    static let growthSoft = dyn(
        light: ui(0xEC, 0xDD, 0xC4),
        dark: ui(0xFF, 0xC1, 0x78, 0.16)
    )
    static let relationships = dyn(
        light: ui(0xB4, 0x75, 0x85),                  // dusty rose
        dark: ui(0xFF, 0x9C, 0xBE)                    // rose
    )
    static let relationshipsSoft = dyn(
        light: ui(0xEC, 0xD6, 0xDB),
        dark: ui(0xFF, 0x9C, 0xBE, 0.16)
    )

    // MARK: - Status mappings (semantic, used by GoalStatus.color)
    static let mint = money       // "Ahead" — sage / mint
    static let blue = accent      // "On track" — North blue
    static let amber = growth     // "Slightly behind" — clay / amber
    static let green = ink2       // "Completed" — muted ink

    // MARK: - Legacy aliases kept for safety; redirected to new tokens
    static let background = bg
    static let card = paper
    static let elevated = paperHi
    static let textSecondary = ink3

    // Semantic aliases used by the North component system.
    static let page = bg
    static let surface = paper
    static let surfaceElevated = paperHi
    static let surfaceInteractive = accentSoft
    static let textPrimary = ink
    static let textSecondaryStrong = ink2
    static let textTertiary = ink3
    static let divider = line
    static let focus = accent
}

extension GoalCategory {
    var softColor: Color {
        switch self {
        case .health: AppColors.healthSoft
        case .money: AppColors.moneySoft
        case .mind: AppColors.mindSoft
        case .growth: AppColors.growthSoft
        case .relationships: AppColors.relationshipsSoft
        }
    }
}
