import SwiftUI

/// _1 聯絡人主頁 — 心語 Heartline
struct HomeContactsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(ContactStore.self) private var store

    let minimizedCall: (contact: SupportContact, startDate: Date)?
    let onResumeMinimizedCall: () -> Void
    let onOpenChatList: () -> Void
    let onOpenProfile: () -> Void
    let onAddContact: () -> Void
    let onEditContact: (SupportContact) -> Void
    let onOpenChatRoom: (SupportContact) -> Void
    let onCallContact: (SupportContact) -> Void

    @State private var contactPendingDeletion: SupportContact?

    private var tokens: HeartlineTokens {
        HeartlineTokens(
            colorScheme: colorScheme,
            palette: store.userProfile.selectedPalette
        )
    }

    var body: some View {
        ZStack {
            tokens.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                topAppBar

                if let active = minimizedCall {
                    minimizedCallBanner(
                        contact: active.contact,
                        startDate: active.startDate
                    )
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        moodCheckInSection
                        trustedPeopleSection
                        hotlinesSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
        }
        #if os(iOS)
            .toolbarVisibility(.hidden, for: .navigationBar)
        #endif
        .alert(
            "確定要刪除「\(contactPendingDeletion?.name ?? "")」嗎？",
            isPresented: Binding(
                get: { contactPendingDeletion != nil },
                set: { if !$0 { contactPendingDeletion = nil } }
            )
        ) {
            Button("刪除", role: .destructive) {
                if let target = contactPendingDeletion {
                    withAnimation(.easeOut(duration: 0.2)) {
                        store.deleteContact(id: target.id)
                    }
                }
                contactPendingDeletion = nil
            }
            Button("取消", role: .cancel) {
                contactPendingDeletion = nil
            }
        } message: {
            Text("刪除後將從你的信任聯絡人清單移除。")
        }
    }

    // MARK: - Top App Bar

    private var topAppBar: some View {
        HStack(spacing: 8) {
            HeartlineBrandMark(tokens: tokens)

            Spacer()

            Button(action: onOpenChatList) {
                HStack(spacing: 6) {
                    Image(systemName: "bubble.left.fill")
                        .font(.system(size: 12, weight: .medium))
                    Text("文字聊天")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(tokens.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(tokens.surfaceContainerLowest, in: Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            Button(action: onOpenProfile) {
                HStack(spacing: 6) {
                    Image(systemName: "person.fill")
                        .font(.system(size: 12, weight: .medium))
                    Text("關於我")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(tokens.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(tokens.surfaceVariant, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private func minimizedCallBanner(contact: SupportContact, startDate: Date)
        -> some View
    {
        Button(action: onResumeMinimizedCall) {
            HStack(spacing: 10) {
                Image(systemName: "phone.fill")
                    .font(.system(size: 13, weight: .semibold))
                Text("通話中 · \(contact.name)")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                TimelineView(.periodic(from: startDate, by: 1)) { timeline in
                    let elapsed = max(
                        0,
                        Int(timeline.date.timeIntervalSince(startDate))
                    )
                    Text(ActiveCallView.formatDuration(elapsed))
                        .font(
                            .system(
                                size: 13,
                                weight: .medium,
                                design: .monospaced
                            )
                        )
                        .monospacedDigit()
                }
                Text("點擊返回")
                    .font(.system(size: 12, weight: .medium))
                    .opacity(0.9)
            }
            .foregroundStyle(tokens.onPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                tokens.primary,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }

    // MARK: - Section 1: Mood Check-in

    private var moodCheckInSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("現在心情如何？")
                    .font(.system(size: 28, weight: .semibold, design: .serif))
                    .foregroundStyle(tokens.onSurface)

                Text("先選一個此刻的感受，\n撥打給信任的人時，對方會先看見你的心情提示。")
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurfaceVariant)
                    .lineSpacing(3)
            }

            FlowLayout(spacing: 8) {
                ForEach(MoodOption.allCases) { mood in
                    let isSelected = store.selectedMood == mood
                    Button {
                        withAnimation(.easeOut(duration: 0.12)) {
                            store.selectedMood = mood
                        }
                    } label: {
                        HStack(spacing: 6) {
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            Text(mood.rawValue)
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundStyle(
                            isSelected
                                ? tokens.onSecondaryContainer
                                : tokens.onSurfaceVariant
                        )
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            isSelected
                                ? tokens.secondaryContainer
                                : tokens.surfaceContainerLowest,
                            in: Capsule()
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(
                                    isSelected
                                        ? tokens.secondary
                                        : tokens.outlineVariant,
                                    lineWidth: 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .padding(.top, 4)
    }

    // MARK: - Section 2: Trusted People

    private var trustedPeopleSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("信任的人")
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(tokens.onSurface)

                Spacer()

                Button(action: onAddContact) {
                    HStack(spacing: 6) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 14, weight: .medium))
                        Text("新增聯絡人")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(tokens.primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(tokens.surfaceContainerLowest, in: Capsule())
                    .overlay(
                        Capsule()
                            .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }

            if store.trustedContacts.isEmpty {
                emptyTrustedCard
            } else {
                VStack(spacing: 8) {
                    ForEach(store.trustedContacts) { contact in
                        trustedContactRow(contact)
                    }
                }
            }
        }
    }

    private func trustedContactRow(_ contact: SupportContact) -> some View {
        HStack(spacing: 12) {
            Text(contact.avatarInitial)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(tokens.primary)
                .frame(width: 44, height: 44)
                .background(tokens.surfaceVariant, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(contact.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tokens.onSurface)

                Text(contact.trustedSubtitle)
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurfaceVariant)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Button {
                onCallContact(contact)
            } label: {
                Image(systemName: "phone.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tokens.onPrimary)
                    .frame(width: 44, height: 44)
                    .background(tokens.primary, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("撥打給\(contact.name)")
        }
        .padding(16)
        .background(
            tokens.surfaceContainerLowest,
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .onTapGesture {
            onEditContact(contact)
        }
        .contextMenu {
            Button {
                onCallContact(contact)
            } label: {
                Label("撥打電話", systemImage: "phone.fill")
            }

            Button {
                onOpenChatRoom(contact)
            } label: {
                Label("傳送文字訊息", systemImage: "bubble.left.fill")
            }

            Button {
                onEditContact(contact)
            } label: {
                Label("編輯聯絡人", systemImage: "pencil")
            }

            Button(role: .destructive) {
                contactPendingDeletion = contact
            } label: {
                Label("刪除聯絡人", systemImage: "trash")
            }
        }
    }

    private var emptyTrustedCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 28))
                .foregroundStyle(tokens.primary.opacity(0.8))

            Text("還沒有加入信任聯絡人")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tokens.onSurface)

            Text("把家人、摯友或伴侶加進來，下次心情低落時就能一鍵撥出並附上心情提示。")
                .font(.system(size: 14))
                .foregroundStyle(tokens.onSurfaceVariant)
                .multilineTextAlignment(.center)

            Button(action: onAddContact) {
                Text("新增第一位信任聯絡人")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(tokens.onPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(tokens.primary, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            tokens.surfaceContainerLowest,
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
        )
    }

    // MARK: - Section 3: 24H Support Hotlines

    private var hotlinesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("24 小時免費專線")
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(tokens.onSurface)

                Text("可直接撥打，專業人員全年無休陪伴傾聽。")
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurfaceVariant)
            }

            VStack(spacing: 8) {
                ForEach(store.helplineContacts) { hotline in
                    hotlineRow(hotline)
                }
            }
        }
    }

    private func hotlineRow(_ hotline: SupportContact) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "headphones")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tokens.onSecondaryContainer)
                .frame(width: 44, height: 44)
                .background(tokens.secondaryContainer, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(hotline.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(tokens.onSurface)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    if let badge = hotline.tollFreeLabel {
                        Text(badge)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(tokens.primary)
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(
                                tokens.surfaceVariant,
                                in: RoundedRectangle(
                                    cornerRadius: 6,
                                    style: .continuous
                                )
                            )
                    }
                }

                HStack(spacing: 8) {
                    Text(hotline.phoneNumber)
                        .font(
                            .system(
                                size: 14,
                                weight: .medium,
                                design: .monospaced
                            )
                        )
                        .monospacedDigit()
                        .foregroundStyle(tokens.primary)

                    Text(hotline.relationship)
                        .font(.system(size: 13))
                        .foregroundStyle(tokens.onSurfaceVariant)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
            }

            Spacer(minLength: 8)

            Button {
                onCallContact(hotline)
            } label: {
                Image(systemName: "phone.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tokens.primary)
                    .frame(width: 44, height: 44)
                    .background(tokens.surfaceContainerLowest, in: Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("撥打 \(hotline.phoneNumber) \(hotline.name)")
        }
        .padding(16)
        .background(
            tokens.surfaceContainerLow,
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
        )
    }
}

#Preview {
    HomeContactsView(
        minimizedCall: nil,
        onResumeMinimizedCall: {},
        onOpenChatList: {},
        onOpenProfile: {},
        onAddContact: {},
        onEditContact: { _ in },
        onOpenChatRoom: { _ in },
        onCallContact: { _ in }
    )
    .environment(ContactStore.previewStore())
}
