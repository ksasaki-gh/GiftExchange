//
//  ParticipantEditorView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import SwiftUI

let giftGenres = [
    "未選択",
    "本・コミック・雑誌",
    "DVD・ミュージック・ゲーム",
    "家電・カメラ・AV機器",
    "パソコン・オフィス用品",
    "ホーム＆キッチン",
    "食品・飲料",
    "ドラッグストア・ビューティー",
    "ベビー・おもちゃ・ホビー",
    "服・シューズ・バッグ・腕時計",
    "スポーツ＆アウトドア",
    "車・バイク・産業用品",
    "その他"
]

struct ParticipantEditorView: View {
    @Environment(\.colorScheme) private var colorScheme

    @Binding var participant: ParticipantDraft

    var body: some View {
        ZStack {
            AppTheme.background(colorScheme)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("参加者入力")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(AppTheme.text(colorScheme))
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    AppSectionHeader(
                        title: "参加者",
                        systemImage: "person.fill",
                        color: AppTheme.green(colorScheme)
                    )

                    AppCard {
                        inputRow(
                            icon: "person",
                            title: "名前",
                            placeholder: "名前を入力",
                            text: $participant.name,
                            color: AppTheme.green(colorScheme)
                        )
                    }

                    AppSectionHeader(
                        title: "ジャンル",
                        systemImage: "gift.fill",
                        color: AppTheme.pink(colorScheme)
                    )

                    AppCard {
                        genrePickerRow(
                            icon: "bag.fill",
                            title: "持参",
                            selection: $participant.broughtGenre,
                            color: AppTheme.pink(colorScheme)
                        )

                        Divider().padding(.leading, 52)

                        genrePickerRow(
                            icon: "heart.fill",
                            title: "希望",
                            selection: $participant.wantedGenre,
                            color: AppTheme.pink(colorScheme)
                        )

                        Divider().padding(.leading, 52)

                        genrePickerRow(
                            icon: "xmark.circle.fill",
                            title: "避けたいジャンル",
                            selection: $participant.ngGenre,
                            color: AppTheme.pink(colorScheme),
                            note: "抽選時に可能な限り考慮します。"
                        )
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func inputRow(
        icon: String,
        title: String,
        placeholder: String,
        text: Binding<String>,
        color: Color
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 24)

            Text(title)
                .foregroundStyle(AppTheme.text(colorScheme))

            Spacer()

            TextField(placeholder, text: text)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(AppTheme.text(colorScheme))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func genrePickerRow(
        icon: String,
        title: String,
        selection: Binding<String>,
        color: Color,
        note: String? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                    .frame(width: 24)

                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.text(colorScheme))

                Spacer()
            }

            if let note {
                Text(note)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))
            }

            Picker(title, selection: selection) {
                ForEach(giftGenres, id: \.self) { genre in
                    Text(genre).tag(genre == "未選択" ? "" : genre)
                }
            }
            .pickerStyle(.menu)
            .tint(color)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
