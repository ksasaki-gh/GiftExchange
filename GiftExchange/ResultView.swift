//
//  ResultView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import SwiftUI

enum ResultDisplayMode {
    case participant
    case organizer
}

struct ResultView: View {
    @Environment(\.colorScheme) private var colorScheme

    let group: GiftGroup
    let mode: ResultDisplayMode

    @State private var currentIndex = 0
    @State private var isResultVisible = false

    var body: some View {
        switch mode {
        case .participant:
            participantResultView

        case .organizer:
            organizerResultView
        }
    }

    private var participantResultView: some View {
        ZStack {
            AppTheme.background(colorScheme)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("参加者向け結果")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(AppTheme.text(colorScheme))
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    if group.results.isEmpty {
                        emptyResultView
                    } else {
                        let result = group.results[currentIndex]

                        AppSectionHeader(
                            title: "\(result.receiverName)さん",
                            systemImage: "person.fill",
                            color: AppTheme.green(colorScheme)
                        )

                        resultCard(result)

                        navigationButtons
                        
                        NavigationLink {
                            QRResultView(
                                result: result,
                                groupName: group.name,
                                eventDate: group.eventDate
                            )
                        } label: {
                            HStack {
                                Spacer()
                                Label("QRコードを表示", systemImage: "qrcode")
                                    .font(.headline)
                                Spacer()
                            }
                            .padding(.vertical, 12)
                            .background(AppTheme.pink(colorScheme))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        
        
    }

    private func resultCard(_ result: DrawResult) -> some View {
        VStack(spacing: 18) {
            if isResultVisible {
                Image(systemName: "gift.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(AppTheme.pink(colorScheme))

                Text("\(result.giverName)さんのプレゼント")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(AppTheme.text(colorScheme))

                Text("ジャンル：\(result.giftGenre.isEmpty ? "未入力" : result.giftGenre)")
                    .font(.headline)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))
            } else {
                Image(systemName: "eye.slash.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))

                Text("結果はまだ隠れています")
                    .font(.title3)
                    .bold()
                    .foregroundStyle(AppTheme.text(colorScheme))

                Text("タップすると表示されます")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 38)
        .padding(.horizontal, 20)
        .background(
            LinearGradient(
                colors: [
                    AppTheme.pink(colorScheme).opacity(colorScheme == .dark ? 0.25 : 0.22),
                    AppTheme.card(colorScheme),
                    AppTheme.green(colorScheme).opacity(colorScheme == .dark ? 0.25 : 0.20)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .shadow(
            color: Color.black.opacity(colorScheme == .dark ? 0.25 : 0.08),
            radius: 14,
            x: 0,
            y: 7
        )
        .padding(.horizontal, 20)
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isResultVisible.toggle()
            }
        }
    }

    private var navigationButtons: some View {
        HStack(spacing: 12) {
            Button {
                currentIndex = max(0, currentIndex - 1)
                isResultVisible = false
            } label: {
                Text("前へ")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppTheme.card(colorScheme))
                    .foregroundStyle(AppTheme.text(colorScheme))
                    .clipShape(Capsule())
            }
            .disabled(currentIndex == 0)
            .opacity(currentIndex == 0 ? 0.4 : 1)

            Text("\(currentIndex + 1) / \(group.results.count)")
                .font(.headline)
                .foregroundStyle(AppTheme.secondaryText(colorScheme))
                .frame(width: 70)

            Button {
                currentIndex = min(group.results.count - 1, currentIndex + 1)
                isResultVisible = false
            } label: {
                Text("次へ")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppTheme.pink(colorScheme))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
            .disabled(currentIndex == group.results.count - 1)
            .opacity(currentIndex == group.results.count - 1 ? 0.4 : 1)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }

    private var organizerResultView: some View {
        ZStack {
            AppTheme.background(colorScheme)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("幹事向け結果")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(AppTheme.text(colorScheme))
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    AppSectionHeader(
                        title: "全員結果一覧",
                        systemImage: "list.bullet",
                        color: AppTheme.pink(colorScheme)
                    )

                    if group.results.isEmpty {
                        emptyResultView
                    } else {
                        AppCard {
                            ForEach(group.results) { result in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("\(result.receiverName)さん")
                                        .font(.headline)
                                        .foregroundStyle(AppTheme.text(colorScheme))

                                    Text("← \(result.giverName)さんのプレゼント")
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.secondaryText(colorScheme))

                                    Text("ジャンル：\(result.giftGenre.isEmpty ? "未入力" : result.giftGenre)")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText(colorScheme))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)

                                if result.id != group.results.last?.id {
                                    Divider().padding(.leading, 16)
                                }
                            }
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var emptyResultView: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 42))
                .foregroundStyle(AppTheme.pink(colorScheme))

            Text("結果がありません")
                .font(.title3)
                .bold()
                .foregroundStyle(AppTheme.text(colorScheme))

            Text("先に抽選を実行してください。")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText(colorScheme))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }
}
