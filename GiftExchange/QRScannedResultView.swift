//
//  QRScannedResultView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/06.
//

import SwiftUI

struct QRScannedResultView: View {
    @Environment(\.colorScheme) private var colorScheme

    let payload: QRPayload

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("読み取り結果")
                .font(.largeTitle)
                .bold()
                .foregroundStyle(AppTheme.text(colorScheme))
                .padding(.horizontal, 20)

            AppSectionHeader(
                title: payload.receiverName,
                systemImage: "person.fill",
                color: AppTheme.green(colorScheme)
            )

            VStack(spacing: 18) {
                Image(systemName: "gift.fill")
                    .font(.system(size: 46))
                    .foregroundStyle(AppTheme.pink(colorScheme))

                Text("\(payload.giverName)さんのプレゼント")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(AppTheme.text(colorScheme))

                Text("ジャンル：\(payload.giftGenre.isEmpty ? "未入力" : payload.giftGenre)")
                    .font(.headline)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))

                Divider()

                Text(payload.groupName)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))

                Text(payload.eventDate)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))
            }
            .frame(maxWidth: .infinity)
            .padding(28)
            .background(AppTheme.card(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .shadow(
                color: Color.black.opacity(colorScheme == .dark ? 0.25 : 0.08),
                radius: 14,
                x: 0,
                y: 7
            )
            .padding(.horizontal, 20)

            Spacer()
        }
        .padding(.top, 20)
    }
}
