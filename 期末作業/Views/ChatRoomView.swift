import SwiftUI

/// _8 安心文字聊天室 — 心語 Heartline
struct ChatRoomView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(ContactStore.self) private var store

    let contact: SupportContact
    let onCallContact: (SupportContact) -> Void

    @State private var draftMessage = ""
    @FocusState private var isInputFocused: Bool

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: store.userProfile.selectedPalette)
    }

    private var messages: [ChatMessage] {
        store.messages(for: contact.id)
    }

    var body: some View {
        ZStack {
            tokens.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                chatHeader
                Divider().overlay(tokens.outlineVariant)

                // Mood Context Banner
                HStack(spacing: 6) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12, weight: .medium))
                    Text("已分享此刻心情：\(store.selectedMood.rawValue)")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(tokens.onSecondaryContainer)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(tokens.secondaryContainer, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(tokens.secondary, lineWidth: 1)
                )
                .padding(.horizontal, 16)
                .padding(.top, 10)

                // Chat Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if messages.isEmpty {
                                Text("不想講電話的時候，可以在這裡用文字慢慢告訴\(contact.name)。")
                                    .font(.system(size: 14))
                                    .foregroundStyle(tokens.onSurfaceVariant)
                                    .multilineTextAlignment(.center)
                                    .padding(24)
                            } else {
                                ForEach(messages) { message in
                                    messageBubble(message)
                                        .id(message.id)
                                }
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: messages.count) {
                        if let lastID = messages.last?.id {
                            withAnimation(.easeOut(duration: 0.2)) {
                                proxy.scrollTo(lastID, anchor: .bottom)
                            }
                        }
                    }
                    .onAppear {
                        if let lastID = messages.last?.id {
                            proxy.scrollTo(lastID, anchor: .bottom)
                        }
                    }
                }

                // Quick Reply & Composer
                Divider().overlay(tokens.outlineVariant)
                composerFooter
            }
        }
        #if os(iOS)
        .toolbarVisibility(.hidden, for: .navigationBar)
        #endif
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") {
                    isInputFocused = false
                }
            }
        }
        .onAppear {
            isInputFocused = true
        }
    }

    // MARK: - Header

    private var chatHeader: some View {
        HStack(spacing: 10) {
            HeartlineBackButton(tokens: tokens) {
                dismiss()
            }

            Text(contact.avatarInitial)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(tokens.primary)
                .frame(width: 40, height: 40)
                .background(.clear, in: Circle())
                .overlay(
                    Circle()
                        .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: 1) {
                Text(contact.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tokens.onSurface)

                Text(contact.isOnline ? "\(contact.relationship) · 線上" : contact.relationship)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(contact.isOnline ? tokens.primary : tokens.onSurfaceVariant)
            }

            Spacer()

            Button {
                onCallContact(contact)
            } label: {
                Image(systemName: "phone.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tokens.onPrimary)
                    .frame(width: 40, height: 40)
                    .background(tokens.primary, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("撥打電話給\(contact.name)")
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }

    // MARK: - Message Bubble

    private func messageBubble(_ message: ChatMessage) -> some View {
        VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 4) {
            Text(message.text)
                .font(.system(size: 14))
                .lineSpacing(3)
                .foregroundStyle(message.isFromUser ? tokens.onPrimary : tokens.onSurface)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    message.isFromUser ? tokens.primary : tokens.surfaceContainerLowest,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(message.isFromUser ? .clear : tokens.outlineVariant, lineWidth: 1)
                )
                .frame(maxWidth: 290, alignment: message.isFromUser ? .trailing : .leading)

            Text(message.formattedTime)
                .font(.system(size: 12, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(tokens.onSurfaceVariant)
        }
        .frame(maxWidth: .infinity, alignment: message.isFromUser ? .trailing : .leading)
    }

    // MARK: - Composer Footer

    private var composerFooter: some View {
        VStack(alignment: .leading, spacing: 10) {
            FlowLayout(spacing: 6) {
                ForEach(DefaultHelplines.quickChatReplies, id: \.self) { reply in
                    Button {
                        send(reply)
                    } label: {
                        Text(reply)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(tokens.onSurfaceVariant)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(tokens.surfaceContainerLow, in: Capsule())
                            .overlay(
                                Capsule()
                                    .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 8) {
                TextField("寫下想說的話⋯⋯", text: $draftMessage)
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurface)
                    .focused($isInputFocused)
                    #if os(iOS)
                    .keyboardType(.default)
                    .textInputAutocapitalization(.sentences)
                    #endif
                    .submitLabel(.send)
                    .onSubmit {
                        send(draftMessage)
                        draftMessage = ""
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(tokens.surfaceContainerLowest, in: Capsule())
                    .overlay(
                        Capsule()
                            .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                    )

                Button {
                    send(draftMessage)
                    draftMessage = ""
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(tokens.onPrimary)
                        .frame(width: 44, height: 44)
                        .background(
                            draftMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? tokens.primary.opacity(0.5)
                                : tokens.primary,
                            in: Circle()
                        )
                }
                .buttonStyle(.plain)
                .disabled(draftMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("傳送訊息")
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 16)
        .background(tokens.surface)
    }

    private func send(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(.easeOut(duration: 0.15)) {
            store.sendMessage(to: contact.id, text: trimmed, isFromUser: true)
        }
    }
}

#Preview {
    ChatRoomView(
        contact: DefaultHelplines.initialTrustedContacts[0],
        onCallContact: { _ in }
    )
    .environment(ContactStore.previewStore())
}
