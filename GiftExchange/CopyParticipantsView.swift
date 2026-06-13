//
//  CopyParticipantsView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/02.
//

import SwiftUI

struct CopyParticipantsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let pastGroups: [GiftGroup]
    let onCopy: ([ParticipantDraft]) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background(colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("履歴からコピー")
                            .font(.largeTitle)
                            .bold()
                            .foregroundStyle(AppTheme.text(colorScheme))
                            .padding(.horizontal, 20)
                            .padding(.top, 16)

                        AppSectionHeader(
                            title: "過去のグループ",
                            systemImage: "clock.fill",
                            color: AppTheme.green(colorScheme)
                        )

                        VStack(spacing: 14) {
                            ForEach(pastGroups) { group in
                                Button {
                                    copyParticipants(from: group)
                                } label: {
                                    groupCard(group)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func groupCard(_ group: GiftGroup) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(group.name)
                .font(.headline)
                .foregroundStyle(AppTheme.text(colorScheme))

            Text(formattedDate(group.eventDate))
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText(colorScheme))

            Text("参加者：\(group.participants.count)人")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText(colorScheme))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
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

    private func copyParticipants(from group: GiftGroup) {
        let copied = group.participants.map {
            ParticipantDraft(
                name: $0.name,
                broughtGenre: $0.broughtGenre,
                wantedGenre: $0.wantedGenre,
                ngGenre: $0.ngGenre
            )
        }

        onCopy(copied)
        dismiss()
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
}
