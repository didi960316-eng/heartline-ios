import SwiftUI

/// _5 來電顯示（親友視角） — 心語 Heartline
struct IncomingCallView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(ContactStore.self) private var store

    let contact: SupportContact
    let onDecline: () -> Void
    let onReplyText: () -> Void
    let onAccept: () -> Void

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: store.userProfile.selectedPalette)
    }

    private var callerDisplayName: String {
        let trimmed = store.userProfile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? contact.name : trimmed
    }

    private var callerAvatar: String {
        let trimmed = store.userProfile.avatarCharacter.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? String(callerDisplayName.prefix(1)) : trimmed
    }

    var body: some View {
        ZStack {
            tokens.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Mood Alert
                HStack(spacing: 6) {
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 13, weight: .medium))
                    Text("心語來電 · 對方此刻\(store.selectedMood.rawValue)")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(tokens.onSecondaryContainer)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(tokens.secondaryContainer, in: Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(tokens.secondary, lineWidth: 1)
                )
                .padding(.top, 24)

                Spacer()

                // Center Caller Info
                VStack(spacing: 16) {
                    Text(callerAvatar)
                        .font(.system(size: 28, weight: .semibold, design: .serif))
                        .foregroundStyle(tokens.primary)
                        .frame(width: 96, height: 96)
                        .background(tokens.surfaceVariant, in: Circle())
                        .overlay(
                            Circle()
                                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                        )
                        .accessibilityLabel("\(callerDisplayName)頭像")

                    Text(callerDisplayName)
                        .font(.system(size: 28, weight: .semibold, design: .serif))
                        .foregroundStyle(tokens.onSurface)

                    // Caller Mood Note
                    Text(store.userProfile.callerMoodPrompt)
                        .font(.system(size: 14))
                        .foregroundStyle(tokens.onSurface)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(16)
                        .frame(maxWidth: 300)
                        .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                        )
                        .padding(.top, 4)
                }
                .padding(.horizontal, 24)

                Spacer()

                // Bottom Incoming Actions
                HStack(spacing: 24) {
                    incomingActionButton(
                        symbol: "phone.down.fill",
                        label: "稍後回電",
                        foreground: tokens.onError,
                        background: tokens.error,
                        borderColor: .clear,
                        accessibilityLabel: "稍後回電",
                        action: onDecline
                    )

                    incomingActionButton(
                        symbol: "bubble.left.fill",
                        label: "文字回覆",
                        foreground: tokens.primary,
                        background: tokens.surfaceContainerLowest,
                        borderColor: tokens.outlineVariant,
                        accessibilityLabel: "改用文字回覆",
                        action: onReplyText
                    )

                    incomingActionButton(
                        symbol: "phone.fill",
                        label: "接聽通話",
                        foreground: tokens.onPrimary,
                        background: tokens.primary,
                        borderColor: .clear,
                        accessibilityLabel: "接聽語音通話",
                        action: onAccept
                    )
                }
                .padding(.bottom, 32)
            }
        }
    }

    private func incomingActionButton(
        symbol: String,
        label: String,
        foreground: Color,
        background: Color,
        borderColor: Color,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 6) {
            Button(action: action) {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(foreground)
                    .frame(width: 56, height: 56)
                    .background(background, in: Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(borderColor, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibilityLabel)

            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(tokens.onSurfaceVariant)
        }
        .frame(width: 78)
    }
}

#Preview {
    IncomingCallView(
        contact: DefaultHelplines.initialTrustedContacts[0],
        onDecline: {},
        onReplyText: {},
        onAccept: {}
    )
    .environment(ContactStore.previewStore())
}
