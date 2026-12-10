//
//  ThemeManager.swift
//  DLogXapp
//

import SwiftUI

@available(iOS 17.0, *)
enum Theme {
    static func background(isDark: Bool) -> Color {
        isDark ? Color.black : Color(white: 0.98)
    }

    static func cardBackground(isDark: Bool) -> Color {
        isDark ? Color(white: 0.12) : Color.white
    }

    static func elevatedCard(isDark: Bool) -> Color {
        isDark ? Color(white: 0.10) : Color.white
    }

    static func cardBorder(isDark: Bool) -> Color {
        isDark ? Color.white.opacity(0.08) : Color.orange.opacity(0.2)
    }

    static func text(isDark: Bool) -> Color {
        isDark ? Color.white : Color.black
    }

    static func subtext(isDark: Bool) -> Color {
        isDark ? Color.gray : Color(white: 0.45)
    }

    static func divider(isDark: Bool) -> Color {
        isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08)
    }
}
