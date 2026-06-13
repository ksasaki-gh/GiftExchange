//
//  AppTheme.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/01.
//

import SwiftUI

struct AppTheme {
    // MARK: - Accent Colors
    static func pink(_ scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color(white: 0.75)
        : Color(red: 0.96, green: 0.39, blue: 0.55)
    }

    static func pinkLight(_ scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color(white: 0.22)
        : Color(red: 1.0, green: 0.88, blue: 0.92)
    }

    static func green(_ scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color(white: 0.65)
        : Color(red: 0.34, green: 0.75, blue: 0.28)
    }

    static func greenLight(_ scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color(white: 0.22)
        : Color(red: 0.88, green: 0.96, blue: 0.86)
    }

    static func cream(_ scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color(white: 0.22)
        : Color(red: 1.0, green: 0.97, blue: 0.90)
    }
    // MARK: - Background
    static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color.black
        : Color(red: 0.99, green: 0.98, blue: 0.97)
    }

    static func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color(white: 0.12)
        : Color.white
    }
    
    // MARK: - Button Colors
    static func primaryButton(_ scheme: ColorScheme) -> Color {
            pink(scheme)
    }

    static func secondaryButton(_ scheme: ColorScheme) -> Color {
        green(scheme)
    }
    
    static func text(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .white : .black
    }

    static func secondaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.65) : Color.gray
    }
}
