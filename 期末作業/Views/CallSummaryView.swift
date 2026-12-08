import SwiftUI

/// _7 通話結束與回顧 — 心語 Heartline
struct CallSummaryView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(ContactStore.self) private var store

    let contact: SupportContact
    let durationSeconds: Int
    let onGoHome: () -> Void
    let onOpenChatRoom: () -> Void

    @State private var sentThankYouNote: String?

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: store.userProfile.selectedPalette)
    }

    var body: some View {
        ZStack {
            tokens.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header Duration Pill
                Text("通話時間 \(ActiveCallView.formatDuration(durationSeconds))")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(tokens.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(tokens.surfaceContainerLow, in: Capsule())
                    .overlay(
                        Capsule()
                            .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                    )
                    .padding(.top, 20)

                Spacer()

                // Main Grounding Summary
                VStack(spacing: 24) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(tokens.primary)
                        .frame(width: 64, height: 64)
                        .background(tokens.surfaceVariant, in: Circle())
                        .overlay(
                            Circle()
                                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                        )

                    VStack(spacing: 8) {
                        Text("辛苦了，\n很高興你願意說出來")
                            .font(.system(size: 28, weight: .semibold, design: .serif))
                            .foregroundStyle(tokens.onSurface)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)

                        Text("剛才與 \(contact.name) 聊了一會兒。\n記得先喝口水，讓自己慢慢平靜下來。")
                            .font(.system(size: 14))
                            .foregroundStyle(tokens.onSurfaceVariant)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }

                    // Quick Thank-you Note Card (for trusted contacts)
                    if contact.category == .trusted {
                        VStack(spacing: 12) {
                            Text("想傳句話謝謝\(contact.name)嗎？")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(tokens.onSurface)

                            FlowLayout(spacing: 8) {
                                ForEach(DefaultHelplines.quickThankYouNotes, id: \.self) { note in
                                    let isSent = sentThankYouNote == note
                                    Button {
                                        withAnimation(.easeOut(duration: 0.12)) {
                                            sentThankYouNote = note
                                            store.sendMessage(to: contact.id, text: note, isFromUser: true)
                                        }
                                    } label: {
                                        Text(note)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(isSent ? tokens.onSecondaryContainer : tokens.onSurfaceVariant)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(
                                                isSent ? tokens.secondaryContainer : tokens.surfaceContainerLow,
                                                in: Capsule()
                                            )
                                            .overlay(
                                                Capsule()
                                                    .strokeBorder(
                                                        isSent ? tokens.secondary : tokens.outlineVariant,
                                                        lineWidth: 1
                                                    )
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .frame(maxWidth: 288)

                            if let note = sentThankYouNote {
                                Text("已傳送「\(note)」給\(contact.name)")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(tokens.primary)
                                    .padding(.top, 2)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: 320)
                        .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal, 24)

                Spacer()

                // Bottom Actions
                VStack(spacing: 10) {
                    Button(action: onGoHome) {
                        Text("回到聯絡人主頁")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(tokens.onPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(tokens.primary, in: Capsule())
                    }
                    .buttonStyle(.plain)

                    if contact.category == .trusted {
                        Button(action: onOpenChatRoom) {
                            Text("前往文字聊天室")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(tokens.onSurfaceVariant)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(tokens.surfaceVariant, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
        #if os(iOS)
        .toolbarVisibility(.hidden, for: .navigationBar)
        #endif
    }
}

#Preview {
    CallSummaryView(
        contact: DefaultHelplines.initialTrustedContacts[0],
        durationSeconds: 284,
        onGoHome: {},
        onOpenChatRoom: {}
    )
    .environment(ContactStore.previewStore())
}
