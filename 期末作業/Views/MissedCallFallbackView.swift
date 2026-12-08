import SwiftUI

/// 未接通後的替代聯繫方式頁面
struct MissedCallFallbackView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(ContactStore.self) private var store

    let contact: SupportContact
    let onOpenChatRoom: (SupportContact) -> Void
    let onCallContact: (SupportContact) -> Void

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: .mistTeal)
    }

    private var alternativeContact: SupportContact? {
        store.alternativeTrustedContact(excluding: contact.id)
    }

    var body: some View {
        ZStack {
            tokens.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        statusSection
                        alternativeContactSection
                        hotlineSection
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

    private var header: some View {
        HStack {
            HeartlineBackButton(tokens: tokens) {
                dismiss()
            }

            Spacer()

            Text("換個方式聯繫")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(tokens.onSurface)

            Spacer()

            Color.clear
                .frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(contact.name)目前可能在忙")
                .font(.system(size: 28, weight: .semibold, design: .serif))
                .foregroundStyle(tokens.onSurface)

            Text("別放在心上，我們已為你保留心情提示。\n你可以先留段文字，或立刻聯繫其他支援。")
                .font(.system(size: 14))
                .foregroundStyle(tokens.onSurfaceVariant)
                .lineSpacing(3)
        }
    }

    private var alternativeContactSection: some View {
        VStack(spacing: 8) {
            actionCard(
                symbol: "bubble.left.fill",
                title: "先傳文字訊息給\(contact.name)",
                description: "讓對方有空時能立刻看見並回覆你",
                foreground: tokens.primary
            ) {
                onOpenChatRoom(contact)
            }

            if let alternativeContact {
                actionCard(
                    symbol: "phone.fill",
                    title:
                        "改撥給\(alternativeContact.name)（\(alternativeContact.relationship)）",
                    description: "同樣會附帶你的心情提示",
                    foreground: tokens.primary
                ) {
                    onCallContact(alternativeContact)
                }
            }
        }
    }

    private var hotlineSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("現在就想找人說話")
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(tokens.onSurface)

                Text("台灣 24 小時免付費專線，隨時都有人接聽。")
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurfaceVariant)
            }

            VStack(spacing: 8) {
                ForEach(store.helplineContacts) { hotline in
                    hotlineCard(hotline)
                }
            }
        }
    }

    private func hotlineCard(_ hotline: SupportContact) -> some View {
        Button {
            onCallContact(hotline)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "headphones")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tokens.onSecondaryContainer)
                    .frame(width: 44, height: 44)
                    .background(tokens.secondaryContainer, in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(hotline.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(tokens.onSurface)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)

                        Spacer(minLength: 0)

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
                            .fixedSize(horizontal: true, vertical: false)
                    }

                    Text(hotline.relationship)
                        .font(.system(size: 13))
                        .foregroundStyle(tokens.onSurfaceVariant)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    if let tollFreeLabel = hotline.tollFreeLabel {
                        Text(tollFreeLabel)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(tokens.primary)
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
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tokens.onSurfaceVariant)
                    .padding(.top, 14)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                tokens.surfaceContainerLow,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(tokens.outlineVariant, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("撥打 \(hotline.name) \(hotline.phoneNumber)")
    }

    private func actionCard(
        symbol: String,
        title: String,
        description: String,
        foreground: Color,
        background: Color? = nil,
        iconBackground: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(foreground)
                    .frame(width: 44, height: 44)
                    .background(
                        iconBackground ?? tokens.surfaceVariant,
                        in: Circle()
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(tokens.onSurface)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(description)
                        .font(.system(size: 14))
                        .foregroundStyle(tokens.onSurfaceVariant)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tokens.onSurfaceVariant)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                background ?? tokens.surfaceContainerLowest,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(tokens.outlineVariant, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MissedCallFallbackView(
        contact: DefaultHelplines.initialTrustedContacts[0],
        onOpenChatRoom: { _ in },
        onCallContact: { _ in }
    )
    .environment(ContactStore.previewStore())
}
