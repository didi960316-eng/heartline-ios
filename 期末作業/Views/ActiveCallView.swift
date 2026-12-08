import SwiftUI

/// _3 通話中頁面 — 心語 Heartline
struct ActiveCallView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(ContactStore.self) private var store

    let contact: SupportContact
    let startDate: Date
    let onMinimize: () -> Void
    let onMissed: () -> Void
    let onEndCall: (Int) -> Void

    @State private var isMuted = false
    @State private var isCameraOn = false

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: store.userProfile.selectedPalette)
    }

    private var statusSubtitle: String {
        if contact.category == .helpline {
            return "24 小時免費專線 · 通話連線中"
        }
        return "\(contact.relationship) · 通話連線中"
    }

    var body: some View {
        ZStack {
            tokens.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Center Callee Identity & Timer
                VStack(spacing: 16) {
                    Group {
                        if contact.category == .helpline {
                            Image(systemName: "headphones")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundStyle(tokens.primary)
                        } else {
                            Text(contact.avatarInitial)
                                .font(.system(size: 28, weight: .semibold, design: .serif))
                                .foregroundStyle(tokens.primary)
                        }
                    }
                    .frame(width: 96, height: 96)
                    .background(tokens.surfaceVariant, in: Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                    )

                    VStack(spacing: 4) {
                        Text(contact.name)
                            .font(.system(size: 28, weight: .semibold, design: .serif))
                            .foregroundStyle(tokens.onSurface)

                        Text(statusSubtitle)
                            .font(.system(size: 14))
                            .foregroundStyle(tokens.onSurfaceVariant)
                    }

                    // Live Call Duration
                    TimelineView(.periodic(from: startDate, by: 1)) { timeline in
                        let elapsed = max(0, Int(timeline.date.timeIntervalSince(startDate)))
                        Text(Self.formatDuration(elapsed))
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(tokens.primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(tokens.surfaceContainerLow, in: Capsule())
                            .overlay(
                                Capsule()
                                    .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                            )
                    }

                    // Comfort Quote Card
                    Text(store.userProfile.comfortQuote)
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
                        .padding(.top, 8)

                    // Optional real phone dial or missed fallback trigger
                    HStack(spacing: 12) {
                        if let phoneURL = contact.phoneURL {
                            Button {
                                store.markContacted(id: contact.id)
                                openURL(phoneURL)
                            } label: {
                                Label("轉系統撥號", systemImage: "phone.arrow.up.right")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(tokens.primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(tokens.surfaceVariant, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }

                        if contact.category == .trusted {
                            Button(action: onMissed) {
                                Text("對方沒接聽？")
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
                    .padding(.top, 4)
                }
                .padding(.horizontal, 16)

                Spacer()

                // Bottom Call Controls
                VStack(spacing: 24) {
                    HStack(spacing: 24) {
                        controlButton(
                            symbol: isMuted ? "mic.slash.fill" : "mic.fill",
                            label: "麥克風",
                            isActive: isMuted,
                            accessibilityLabel: "開關麥克風"
                        ) {
                            withAnimation(.easeOut(duration: 0.12)) {
                                isMuted.toggle()
                            }
                        }

                        controlButton(
                            symbol: isCameraOn ? "video.fill" : "video.slash.fill",
                            label: "開啟鏡頭",
                            isActive: isCameraOn,
                            accessibilityLabel: "開關鏡頭"
                        ) {
                            withAnimation(.easeOut(duration: 0.12)) {
                                isCameraOn.toggle()
                            }
                        }

                        controlButton(
                            symbol: "arrow.down.right.and.arrow.up.left",
                            label: "縮小頁面",
                            isActive: false,
                            accessibilityLabel: "縮小頁面"
                        ) {
                            onMinimize()
                        }
                    }

                    Button {
                        let elapsed = max(1, Int(Date().timeIntervalSince(startDate)))
                        store.markContacted(id: contact.id)
                        onEndCall(elapsed)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "phone.down.fill")
                                .font(.system(size: 16, weight: .semibold))
                            Text("結束通話")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundStyle(tokens.onError)
                        .frame(maxWidth: 300)
                        .padding(.vertical, 15)
                        .background(tokens.error, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
    }

    private func controlButton(
        symbol: String,
        label: String,
        isActive: Bool,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 6) {
            Button(action: action) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(isActive ? tokens.onPrimary : tokens.onSurface)
                    .frame(width: 56, height: 56)
                    .background(
                        isActive ? tokens.primary : tokens.surfaceContainerLowest,
                        in: Circle()
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(isActive ? .clear : tokens.outlineVariant, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibilityLabel)

            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(tokens.onSurfaceVariant)
        }
        .frame(width: 76)
    }

    static func formatDuration(_ totalSeconds: Int) -> String {
        let mins = totalSeconds / 60
        let secs = totalSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

#Preview {
    ActiveCallView(
        contact: DefaultHelplines.initialTrustedContacts[0],
        startDate: Date().addingTimeInterval(-284),
        onMinimize: {},
        onMissed: {},
        onEndCall: { _ in }
    )
    .environment(ContactStore.previewStore())
}
