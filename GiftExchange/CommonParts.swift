//
//  CommonParts.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/01.
//

import SwiftUI

struct AppSectionHeader: View {
    @Environment(\.colorScheme) private var colorScheme

    let title: String
    let systemImage: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.headline)

            Text(title)
                .font(.headline)
                .bold()
        }
        .foregroundStyle(color)
        .padding(.horizontal, 20)
        .padding(.top, 18)
    }
}

struct AppPillButton: View {
    let title: String
    let color: Color
    let textColor: Color
    let action: () -> Void

    init(
        _ title: String,
        color: Color,
        textColor: Color = .white,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.color = color
        self.textColor = textColor
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .bold()
                .foregroundStyle(textColor)
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
                .background(color)
                .clipShape(Capsule())
                .shadow(color: color.opacity(0.25), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }
}

struct AppCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme

    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .padding(.vertical, 8)
        .background(AppTheme.card(colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(
            color: Color.black.opacity(colorScheme == .dark ? 0.25 : 0.08),
            radius: 12,
            x: 0,
            y: 6
        )
        .padding(.horizontal, 20)
    }
}
