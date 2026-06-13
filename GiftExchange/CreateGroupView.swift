//
//  CreateGroupView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import SwiftUI
import SwiftData

struct CreateGroupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme

    @Query(sort: \GiftGroup.eventDate, order: .reverse) private var pastGroups: [GiftGroup]
    
    @State private var groupName = ""
    @State private var eventDate = Date()
    @State private var budgetText = ""
    @State private var participants: [ParticipantDraft] = [
        ParticipantDraft(),
        ParticipantDraft()
    ]

    @State private var errorMessage = ""
    @State private var showingError = false
    
    @State private var showingCopySheet = false
    
    @FocusState private var focusedField: Field?

    enum Field {
        case groupName
        case budget
    }
    
    @State private var showingDatePicker = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background(colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        topBar

                        Text("グループ作成")
                            .font(.largeTitle)
                            .bold()
                            .padding(.horizontal, 20)
                            .padding(.top, 10)

                        AppSectionHeader(
                            title: "グループ情報",
                            systemImage: "person.2.fill",
                            color: AppTheme.pink(colorScheme)
                        )

                        AppCard {
                            HStack(spacing: 14) {
                                rowTitle(
                                    icon: "pencil",
                                    title: "グループ名",
                                    color: AppTheme.pink(colorScheme)
                                )

                                Spacer()

                                TextField("グループ名を入力", text: $groupName)
                                    .focused($focusedField, equals: .groupName)
                                    .submitLabel(.done)
                                    .multilineTextAlignment(.trailing)
                                    .foregroundStyle(AppTheme.text(colorScheme))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)

                            Divider().padding(.leading, 52)

                            Button {
                                showingDatePicker = true
                            } label: {
                                HStack(spacing: 14) {
                                    rowTitle(
                                        icon: "calendar",
                                        title: "開催日",
                                        color: AppTheme.pink(colorScheme)
                                    )

                                    Spacer()

                                    Text(formattedDate(eventDate))
                                        .foregroundStyle(AppTheme.secondaryText(colorScheme))
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                            .buttonStyle(.plain)

                            Divider().padding(.leading, 52)

                            HStack(spacing: 14) {
                                rowTitle(
                                    icon: "yensign.circle",
                                    title: "予算（円）",
                                    color: AppTheme.pink(colorScheme)
                                )

                                Spacer()

                                TextField("予算を入力", text: $budgetText)
                                    .keyboardType(.numberPad)
                                    .focused($focusedField, equals: .budget)
                                    .multilineTextAlignment(.trailing)
                                    .foregroundStyle(AppTheme.text(colorScheme))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            
                        }
                        .onTapGesture {
                            focusedField = nil
                        }

                        AppSectionHeader(
                            title: "参加者",
                            systemImage: "person.fill",
                            color: AppTheme.green(colorScheme)
                        )
                        //v1.1追加
                        if !pastGroups.isEmpty {
                            Button {
                                showingCopySheet = true
                            } label: {
                                HStack {
                                    Image(systemName: "clock.arrow.circlepath")
                                    Text("履歴から参加者をコピー")
                                        .fontWeight(.bold)
                                }
                                .foregroundStyle(AppTheme.green(colorScheme))
                                .padding(.horizontal, 20)
                            }
                            .buttonStyle(.plain)
                        }
                        
                        AppCard {
                            ForEach(participants.indices, id: \.self) { index in
                                let participant = participants[index]
                                NavigationLink {
                                    ParticipantEditorView(participant: $participants[index])
                                } label: {
                                    HStack {
                                        NavigationLink {
                                            ParticipantEditorView(participant: $participants[index])
                                        } label: {
                                            HStack {
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(participant.name.isEmpty ? "名前未入力" : participant.name)
                                                        .foregroundStyle(AppTheme.text(colorScheme))

                                                    Text("持参：\(participant.broughtGenre.isEmpty ? "未入力" : participant.broughtGenre)")
                                                        .font(.caption)
                                                        .foregroundStyle(AppTheme.secondaryText(colorScheme))
                                                }

                                                Spacer()

                                                Image(systemName: "chevron.right")
                                                    .foregroundStyle(.secondary)
                                            }
                                        }

                                        // ←追加（削除ボタン）
                                        Button {
                                            participants.remove(at: index)
                                        } label: {
                                            Image(systemName: "minus.circle.fill")
                                                .foregroundStyle(participants.count <= 2 ? .gray : .red)
                                        }
                                        .disabled(participants.count <= 2)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                }
                                .buttonStyle(.plain)

                                if participant.id != participants.last?.id {
                                    Divider().padding(.leading, 16)
                                }
                            }
                        }

                        AppPillButton(
                            "参加者を追加",
                            color: AppTheme.green(colorScheme)
                        ) {
                            participants.append(ParticipantDraft())
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 6)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationBarHidden(true)
            .alert("入力エラー", isPresented: $showingError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
            .sheet(isPresented: $showingCopySheet) {//v1.1
                CopyParticipantsView(
                    pastGroups: pastGroups,
                    onCopy: { copiedParticipants in
                        participants = copiedParticipants
                        showingCopySheet = false
                    }
                )
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button("完了") {
                        focusedField = nil
                    }
                }
            }
            .sheet(isPresented: $showingDatePicker) {
                NavigationStack {
                    VStack {
                        DatePicker(
                            "開催日",
                            selection: $eventDate,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .padding()

                        Spacer()
                    }
                    .navigationTitle("開催日を選択")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("決定") {
                                showingDatePicker = false
                            }
                            .fontWeight(.bold)
                        }

                        ToolbarItem(placement: .topBarLeading) {
                            Button("キャンセル") {
                                showingDatePicker = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }

    private var topBar: some View {
        HStack {
            AppPillButton(
                "キャンセル",
                color: AppTheme.card(colorScheme),
                textColor: AppTheme.text(colorScheme)
            ) {
                dismiss()
            }

            Spacer()

            AppPillButton(
                "保存",
                color: AppTheme.pink(colorScheme)
            ) {
                validateAndSave()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
    }

    private func rowTitle(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 24)

            Text(title)
                .foregroundStyle(AppTheme.text(colorScheme))
        }
    }

    private func inputRow(
        icon: String,
        title: String,
        placeholder: String,
        text: Binding<String>,
        color: Color,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        HStack(spacing: 14) {
            rowTitle(icon: icon, title: title, color: color)

            Spacer()

            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(AppTheme.text(colorScheme))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func validateAndSave() {
        let trimmedGroupName = groupName.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedGroupName.isEmpty else {
            showError("グループ名を入力してください。")
            return
        }

        guard let budget = Int(budgetText), budget > 0 else {
            showError("予算は1円以上の数字で入力してください。")
            return
        }

        let validParticipants = participants
            .map {
                ParticipantDraft(
                    id: $0.id,
                    name: $0.name.trimmingCharacters(in: .whitespacesAndNewlines),
                    broughtGenre: $0.broughtGenre.trimmingCharacters(in: .whitespacesAndNewlines),
                    wantedGenre: $0.wantedGenre.trimmingCharacters(in: .whitespacesAndNewlines),
                    ngGenre: $0.ngGenre.trimmingCharacters(in: .whitespacesAndNewlines)
                )
            }
            .filter { !$0.name.isEmpty }

        guard validParticipants.count >= 2 else {
            showError("参加者は2人以上入力してください。")
            return
        }

        let names = validParticipants.map { $0.name }

        guard Set(names).count == names.count else {
            showError("同じ名前の参加者がいます。")
            return
        }

        let savedParticipants = validParticipants.map {
            Participant(
                name: $0.name,
                broughtGenre: $0.broughtGenre,
                wantedGenre: $0.wantedGenre,
                ngGenre: $0.ngGenre
            )
        }

        let group = GiftGroup(
            name: trimmedGroupName,
            eventDate: eventDate,
            budget: budget,
            participants: savedParticipants
        )

        modelContext.insert(group)
        dismiss()
    }

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
    
}

struct ParticipantDraft: Identifiable {
    var id = UUID()
    var name = ""
    var broughtGenre = ""
    var wantedGenre = ""
    var ngGenre = ""
}
