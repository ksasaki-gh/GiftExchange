//
//  ContentView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme

    @Query(sort: \GiftGroup.eventDate, order: .reverse) private var groups: [GiftGroup]

    private static let privacyPolicyURL = URL(string: "https://ksasaki-gh.github.io/prekuji/privacy.html")

    @State private var showingCreate = false

    @State private var deletingGroup: GiftGroup?
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background(colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            Text("プレゼント交換")
                                .font(.largeTitle)
                                .bold()

                            Spacer()

                            AppPillButton(
                                "作成",
                                color: AppTheme.pink(colorScheme)
                            ) {
                                showingCreate = true
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        
                        NavigationLink {
                            QRScannerView()
                        } label: {
                            HStack {
                                Spacer()
                                Label("QRコードを読み取る", systemImage: "qrcode.viewfinder")
                                    .font(.headline)
                                    .bold()
                                Spacer()
                            }
                            .padding(.vertical, 14)
                            .background(AppTheme.green(colorScheme))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                        
                        if let url = Self.privacyPolicyURL {
                            Link(destination: url) {
                                Label("プライバシーポリシー", systemImage: "hand.raised")
                                    .font(.footnote)
                                    .frame(minHeight: 44, alignment: .leading)
                                    .contentShape(Rectangle())
                            }
                            .padding(.horizontal, 20)
                            .accessibilityHint("ブラウザで開きます")
                        }

                        if groups.isEmpty {
                            emptyView
                        } else {
                            AppSectionHeader(
                                title: "履歴",
                                systemImage: "clock.fill",
                                color: AppTheme.green(colorScheme)
                            )

                            VStack(spacing: 14) {
                                ForEach(groups) { group in
                                    NavigationLink {
                                        GroupDetailView(group: group)
                                    } label: {
                                        historyCard(group)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingCreate) {
                CreateGroupView()
            }
            .alert("履歴を削除しますか？", isPresented: $showingDeleteAlert) {
                Button("キャンセル", role: .cancel) {}

                Button("削除", role: .destructive) {
                    deleteSelectedGroup()
                }
            } message: {
                Text("この履歴と抽選結果は削除されます。")
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "gift.fill")
                .font(.system(size: 46))
                .foregroundStyle(AppTheme.pink(colorScheme))

            Text("履歴がありません")
                .font(.title3)
                .bold()

            Text("右上の作成ボタンから、プレゼント交換グループを作成してください。")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText(colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 100)
    }

    private func historyCard(_ group: GiftGroup) -> some View {
        HStack(spacing: 14) {
            Circle()
                .fill(AppTheme.pink(colorScheme))
                .frame(width: 14, height: 14)

            VStack(alignment: .leading, spacing: 6) {
                Text(group.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.text(colorScheme))

                Text(group.eventDate, style: .date)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))

                Text("予算：\(group.budget)円 / 参加者：\(group.participants.count)人")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))
            }

            Spacer()

            Button {
                deletingGroup = group
                showingDeleteAlert = true
            } label: {
                Image(systemName: "trash.fill")
                    .foregroundStyle(AppTheme.pink(colorScheme))
            }
            .buttonStyle(.plain)
        }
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
    
    private func deleteSelectedGroup() {
        guard let deletingGroup else { return }

        modelContext.delete(deletingGroup)
        self.deletingGroup = nil
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
