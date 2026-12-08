import SwiftUI

/// _1 撥號中全螢幕覆蓋層 — 心語 Heartline
struct CallingOverlayView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(ContactStore.self) private var store

    let contact: SupportContact
    let onConnected: () -> Void
    let onMissed: () -> Void
    let onCancel: () -> Void

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: store.userProfile.selectedPalette)
    }

    private var badgeText: String {
        if contact.category == .trusted {
            if contact.sendMoodPrompt {
                return "已附帶心情提示：\(store.selectedMood.rawValue)"
            } else {
                return "正在撥打給信任聯絡人"
            }
        } else {
            return "24 小時免費專業諮詢專線"
        }
    }

    var body: some View {
        ZStack {
            tokens.primary.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 12) {
                    Text(badgeText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(tokens.onPrimaryContainer)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(tokens.primaryContainer, in: Capsule())

                    Text(contact.category == .helpline ? "\(contact.phoneNumber) \(contact.name)" : contact.name)
                        .font(.system(size: 28, weight: .semibold, design: .serif))
                        .foregroundStyle(tokens.onPrimary)
                        .padding(.top, 8)
                        .multilineTextAlignment(.center)

                    Text(contact.phoneNumber)
                        .font(.system(size: 14, weight: .medium, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(tokens.onPrimaryContainer)

                    Text("正在為你接通，深呼吸，我在這裡。")
                        .font(.system(size: 14))
                        .foregroundStyle(tokens.onPrimaryContainer)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 32)

                Spacer()

                VStack(spacing: 20) {
                    HStack(spacing: 12) {
                        if let phoneURL = contact.phoneURL {
                            Button {
                                store.markContacted(id: contact.id)
                                openURL(phoneURL)
                            } label: {
                                Label("系統電話撥打", systemImage: "phone.arrow.up.right")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(tokens.onPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(tokens.primaryContainer, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }

                        if contact.category == .trusted {
                            Button(action: onMissed) {
                                Text("模擬對方未接")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(tokens.onPrimaryContainer)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(tokens.primaryContainer.opacity(0.65), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button(action: onCancel) {
                        Image(systemName: "phone.down.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(tokens.onError)
                            .frame(width: 64, height: 64)
                            .background(tokens.error, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("結束通話")
                }
                .padding(.bottom, 40)
            }
        }
        .task(id: contact.id) {
            try? await Task.sleep(for: .seconds(1.8))
            if !Task.isCancelled {
                onConnected()
            }
        }
    }
}

#Preview {
    CallingOverlayView(
        contact: DefaultHelplines.initialTrustedContacts[0],
        onConnected: {},
        onMissed: {},
        onCancel: {}
    )
    .environment(ContactStore.previewStore())
}
