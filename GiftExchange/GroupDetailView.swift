//
//  GroupDetailView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import SwiftUI
import SwiftData

struct GroupDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    private struct SavedGroup {
        // Keep the context alive while its models are displayed.
        let context: ModelContext
        let group: GiftGroup
    }

    private let initialGroup: GiftGroup
    @State private var savedGroup: SavedGroup?

    init(group: GiftGroup) {
        initialGroup = group
    }

    private var group: GiftGroup {
        savedGroup?.group ?? initialGroup
    }

    @State private var errorMessage = ""
    @State private var showingError = false
    @State private var allowPastDuplicate = false
    @State private var confirmingRedraw = false
    @State private var confirmingHistoryOverride = false

    private var hasDrawn: Bool {
        !group.results.isEmpty
    }
    
    var body: some View {
        ZStack {
            AppTheme.background(colorScheme)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    titleArea

                    AppSectionHeader(
                        title: "グループ情報",
                        systemImage: "person.2.fill",
                        color: AppTheme.pink(colorScheme)
                    )

                    AppCard {
                        infoRow(title: "開催日", value: formattedDate(group.eventDate))
                        Divider().padding(.leading, 16)
                        infoRow(title: "予算", value: "\(group.budget)円")
                        Divider().padding(.leading, 16)
                        infoRow(title: "参加者", value: "\(group.participants.count)人")
                    }

                    AppSectionHeader(
                        title: "参加者",
                        systemImage: "person.fill",
                        color: AppTheme.green(colorScheme)
                    )

                    AppCard {
                        ForEach(group.participants) { participant in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(participant.name)
                                    .font(.headline)
                                    .foregroundStyle(AppTheme.text(colorScheme))

                                Text("持参：\(emptyText(participant.broughtGenre))")
                                Text("希望：\(emptyText(participant.wantedGenre))")
                                Text("避けたいジャンル：\(emptyText(participant.ngGenre))")
                            }
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText(colorScheme))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)

                            if participant.id != group.participants.last?.id {
                                Divider().padding(.leading, 16)
                            }
                        }
                    }

                    actionArea
                }
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            if savedGroup == nil && !modelContext.hasChanges {
                savedGroup = try? loadSavedGroup()
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .alert("抽選をやり直しますか？", isPresented: $confirmingRedraw) {
            Button("キャンセル", role: .cancel) {}
            Button("再抽選する") { validateAndDraw() }
        } message: {
            Text("共有済みのQRコードには、引き続き以前の結果が表示されます。")
        }
        .alert("過去と同じ組み合わせを許可しますか？", isPresented: $confirmingHistoryOverride) {
            Button("キャンセル", role: .cancel) {}
            Button("許可して抽選") { executeDraw(allowingHistory: true) }
        } message: {
            Text("試行上限までに候補が見つかりませんでした。ほかのグループの過去結果と同じ組み合わせも候補に含めます。")
        }
        .alert("確認してください", isPresented: $showingError) {
            Button("OK") {}
        } message: {
            Text(errorMessage)
        }
    }

    private var titleArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(group.name)
                .font(.largeTitle)
                .bold()
                .foregroundStyle(AppTheme.text(colorScheme))

            Text("内容を確認して抽選できます")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText(colorScheme))
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    private var actionArea: some View {
        VStack(spacing: 12) {

            Toggle(isOn: $allowPastDuplicate) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("過去と同じ組み合わせを許可")
                        .font(.headline)
                        .foregroundStyle(AppTheme.text(colorScheme))

                    Text("オンにすると過去の組み合わせも抽選対象になります")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText(colorScheme))
                }
            }
            .tint(AppTheme.green(colorScheme))
            .padding(18)
            .background(AppTheme.card(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .padding(.horizontal, 20)

            if !hasDrawn {
                Button {
                    validateAndDraw()
                } label: {
                    HStack {
                        Spacer()
                        Label("抽選する", systemImage: "shuffle")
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
            } else {
                Button {
                    confirmingRedraw = true
                } label: {
                    HStack {
                        Spacer()
                        Label("抽選をやり直す", systemImage: "arrow.clockwise")
                            .font(.headline)
                            .bold()
                        Spacer()
                    }
                    .padding(.vertical, 14)
                    .background(AppTheme.pink(colorScheme))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
            }

            // 結果表示（これは常に表示）
            if !group.results.isEmpty {
                NavigationLink {
                    ResultView(group: group, mode: .participant)
                } label: {
                    resultButton("参加者向け：1人ずつ表示", icon: "person.fill", color: AppTheme.pink(colorScheme))
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ResultView(group: group, mode: .organizer)
                } label: {
                    resultButton("幹事向け：全員結果一覧", icon: "list.bullet", color: AppTheme.pink(colorScheme))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func resultButton(_ title: String, icon: String, color: Color) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(AppTheme.card(colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(
            color: Color.black.opacity(colorScheme == .dark ? 0.25 : 0.08),
            radius: 10,
            x: 0,
            y: 5
        )
        .padding(.horizontal, 20)
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(AppTheme.text(colorScheme))

            Spacer()

            Text(value)
                .foregroundStyle(AppTheme.secondaryText(colorScheme))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func validateAndDraw() {
        guard group.participants.count >= 2 else {
            showError("抽選には参加者が2人以上必要です。")
            return
        }

        let names = group.participants.map {
            $0.name.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        guard !names.contains(where: { $0.isEmpty }) else {
            showError("名前が未入力の参加者がいます。")
            return
        }

        guard Set(names).count == names.count else {
            showError("同じ名前の参加者がいます。")
            return
        }

        if hasDrawn && names.count == 2 {
            showError("参加者が2人の場合、交換の組み合わせは1通りです。現在の結果を保持します。")
            return
        }

        executeDraw(allowingHistory: allowPastDuplicate)
    }

    private func executeDraw(allowingHistory: Bool) {
        let target: SavedGroup
        let blocked: [[DrawResult]]

        do {
            // A just-created group may still be waiting for autosave.
            if modelContext.hasChanges {
                try modelContext.save()
            }
            target = try loadSavedGroup()
            blocked = allowingHistory ? [] : try pastResultsForSameMembers(as: target)
        } catch {
            showSaveError()
            return
        }

        let previous = target.group.results
        let newResults: [DrawResult]
        do {
            newResults = try DrawEngine.draw(
                participants: target.group.participants,
                previousResults: previous,
                blockedResults: blocked
            )
        } catch DrawError.failedToDraw where !blocked.isEmpty {
            confirmingHistoryOverride = true
            return
        } catch {
            showError(error.localizedDescription)
            return
        }

        for result in newResults {
            target.context.insert(result)
        }
        target.group.results = newResults
        for result in previous {
            target.context.delete(result)
        }

        do {
            try target.context.save()
            savedGroup = target
        } catch {
            // The staging context has no autosave and is never displayed on failure.
            showSaveError()
        }
    }

    private func loadSavedGroup() throws -> SavedGroup {
        let context = ModelContext(modelContext.container)
        context.autosaveEnabled = false
        let id = initialGroup.persistentModelID
        let descriptor = FetchDescriptor<GiftGroup>(
            predicate: #Predicate { $0.persistentModelID == id }
        )
        guard let group = try context.fetch(descriptor).first else {
            throw CocoaError(.fileNoSuchFile)
        }
        return SavedGroup(context: context, group: group)
    }

    private func showSaveError() {
        showError("抽選結果を保存できませんでした。以前の状態を保持しました。")
    }

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }

    private func emptyText(_ text: String) -> String {
        text.isEmpty ? "未入力" : text
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
    
    private func pastResultsForSameMembers(as target: SavedGroup) throws -> [[DrawResult]] {
        let currentNames = Set(target.group.participants.map { $0.name })
        let groups = try target.context.fetch(FetchDescriptor<GiftGroup>())

        return groups
            .filter { pastGroup in
                pastGroup.id != target.group.id &&
                !pastGroup.results.isEmpty &&
                Set(pastGroup.participants.map { $0.name }) == currentNames
            }
            .map { $0.results }
    }
}
