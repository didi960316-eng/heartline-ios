import SwiftUI

/// _4 引導歡迎頁 — 心語 Heartline
struct WelcomeView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(ContactStore.self) private var store

    let onSkip: () -> Void
    let onAddFirstContact: () -> Void
    let onExploreHome: () -> Void

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: store.userProfile.selectedPalette)
    }

    var body: some View {
        ZStack {
            tokens.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                HStack {
                    HeartlineBrandMark(tokens: tokens)
                    Spacer()
                    Button(action: onSkip) {
                        Text("略過")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(tokens.onSurfaceVariant)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Hero Copy
                        VStack(alignment: .leading, spacing: 16) {
                            Image(systemName: "sun.haze.fill")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundStyle(tokens.onSecondaryContainer)
                                .frame(width: 56, height: 56)
                                .background(tokens.secondaryContainer, in: Circle())
                                .overlay(
                                    Circle()
                                        .strokeBorder(tokens.secondary, lineWidth: 1)
                                )

                            VStack(alignment: .leading, spacing: 8) {
                                Text("心情不好的時候，\n這裡總有人聽你說。")
                                    .font(.system(size: 28, weight: .semibold, design: .serif))
                                    .foregroundStyle(tokens.onSurface)
                                    .lineSpacing(4)

                                Text("不需要組織複雜的文字。當你感到低落或孤單，點選此刻心情，就能直接打給信任的人或 24 小時免費專線。")
                                    .font(.system(size: 14))
                                    .foregroundStyle(tokens.onSurfaceVariant)
                                    .lineSpacing(4)
                            }
                        }
                        .padding(.top, 16)

                        // Two Key Reassurances
                        VStack(spacing: 10) {
                            reassuranceCard(
                                symbol: "headphones",
                                title: "內建 24 小時免付費專線",
                                description: "剛下載即預設 1925 安心專線、1980 張老師專線與 1995 生命線，隨時都能一鍵撥打。"
                            )

                            reassuranceCard(
                                symbol: "bell.badge.fill",
                                title: "先選心情，再撥給信任的人",
                                description: "撥號時自動附帶你的心情狀態，讓親友接起電話前就知道你需要被傾聽。"
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                }

                // Bottom Actions
                VStack(spacing: 10) {
                    Button(action: onAddFirstContact) {
                        Text("新增第一位信任聯絡人")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(tokens.onPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(tokens.primary, in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(action: onExploreHome) {
                        Text("先看看預設專線與主頁")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(tokens.onSurfaceVariant)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(tokens.surfaceVariant, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
        }
    }

    private func reassuranceCard(symbol: String, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tokens.primary)
                .frame(width: 40, height: 40)
                .background(tokens.surfaceVariant, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tokens.onSurface)

                Text(description)
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurfaceVariant)
                    .lineSpacing(3)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
        )
    }
}

#Preview {
    WelcomeView(onSkip: {}, onAddFirstContact: {}, onExploreHome: {})
        .environment(ContactStore.previewStore(onboarded: false))
}
