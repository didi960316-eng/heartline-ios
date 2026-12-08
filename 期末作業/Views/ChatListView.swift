import SwiftUI

/// _10 選擇聊天對象 — 心語 Heartline
struct ChatListView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(ContactStore.self) private var store

    let onAddContact: () -> Void
    let onSelectContact: (SupportContact) -> Void

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: store.userProfile.selectedPalette)
    }

    var body: some View {
        ZStack {
            tokens.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                // Contextual Header
                HStack(spacing: 12) {
                    HeartlineBackButton(tokens: tokens) {
                        dismiss()
                    }

                    Text("選擇聊天對象")
                        .font(.system(size: 18, weight: .semibold, design: .serif))
                        .foregroundStyle(tokens.onSurface)

                    Spacer()

                    Button(action: onAddContact) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(tokens.primary)
                            .frame(width: 40, height: 40)
                            .background(tokens.surfaceContainerLowest, in: Circle())
                            .overlay(
                                Circle()
                                    .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("新增信任聯絡人")
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Text("不想講電話的時候，點選一位信任的人，\n用文字慢慢說出此刻的感受。")
                            .font(.system(size: 14))
                            .foregroundStyle(tokens.onSurfaceVariant)
                            .lineSpacing(4)
                            .padding(.top, 4)

                        // Chat Contacts List
                        if store.trustedContacts.isEmpty {
                            emptyChatContactsCard
                        } else {
                            VStack(spacing: 8) {
                                ForEach(store.trustedContacts) { contact in
                                    Button {
                                        onSelectContact(contact)
                                    } label: {
                                        chatContactRow(contact)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // Gentle Fallback Note
                        VStack(alignment: .leading, spacing: 4) {
                            Text("需要立即語音陪伴嗎？")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(tokens.onSurface)

                            Text("如果現在想直接找人說說話，可以隨時回到主頁一鍵撥打 1925、1980 或 1995 免付費專線。")
                                .font(.system(size: 14))
                                .foregroundStyle(tokens.onSurfaceVariant)
                                .lineSpacing(3)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(tokens.surfaceContainerLow, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                        )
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
    }

    private func chatContactRow(_ contact: SupportContact) -> some View {
        let lastMessage = store.lastMessage(for: contact.id)
        let previewText = lastMessage?.text ?? (contact.note.isEmpty ? contact.relationship : contact.note)
        let timeText = formattedRelativeDate(lastMessage?.timestamp)

        return HStack(spacing: 12) {
            Text(contact.avatarInitial)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(tokens.primary)
                .frame(width: 48, height: 48)
                .background(tokens.surfaceVariant, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(contact.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(tokens.onSurface)

                    if contact.isOnline {
                        Text("線上")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(tokens.primary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(tokens.surfaceVariant, in: Capsule())
                    } else {
                        Text(contact.relationship)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(tokens.onSurfaceVariant)
                    }
                }

                Text(previewText)
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurfaceVariant)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 6) {
                Text(timeText)
                    .font(.system(size: 12, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(tokens.onSurfaceVariant)

                Image(systemName: "bubble.left")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(contact.isOnline ? tokens.primary : tokens.onSurfaceVariant)
            }
        }
        .padding(16)
        .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
        )
    }

    private var emptyChatContactsCard: some View {
        VStack(spacing: 12) {
            Text("還沒有信任聯絡人")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tokens.onSurface)

            Text("先新增一位你信任的親友，就能隨時在這裡用文字慢慢聊聊。")
                .font(.system(size: 14))
                .foregroundStyle(tokens.onSurfaceVariant)
                .multilineTextAlignment(.center)

            Button(action: onAddContact) {
                Text("新增信任聯絡人")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(tokens.onPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(tokens.primary, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
        )
    }

    private func formattedRelativeDate(_ date: Date?) -> String {
        guard let date else { return "剛加入" }
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            return formatter.string(from: date)
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "zh_Hant_TW")
            formatter.dateFormat = "E"
            return formatter.string(from: date)
        }
    }
}

#Preview {
    ChatListView(onAddContact: {}, onSelectContact: { _ in })
        .environment(ContactStore.previewStore())
}
