import SwiftUI

/// _9 關於我與設定 — 心語 Heartline
struct ProfileSettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(ContactStore.self) private var store

    let onPreviewIncomingCall: () -> Void
    let onReplayWelcome: () -> Void

    @State private var draftProfile: UserProfile = .default
    @State private var showSavedBanner = false
    @FocusState private var focusedField: InputField?

    private enum InputField: Hashable {
        case displayName
        case comfortQuote
        case callerMoodPrompt
    }

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: draftProfile.selectedPalette)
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
                    Text("關於我")
                        .font(.system(size: 18, weight: .semibold, design: .serif))
                        .foregroundStyle(tokens.onSurface)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        avatarAndNameSection
                        comfortQuoteSection
                        callerMoodPromptSection
                        appearanceModeSection
                        generalSettingsSection
                        experiencePreviewSection
                        saveButtonSection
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
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") {
                    focusedField = nil
                }
            }
        }
        .onAppear {
            store.userProfile.selectedPalette = .mistTeal
            draftProfile = store.userProfile
            focusedField = .displayName
        }
    }

    // MARK: - Section 1: Avatar & Display Name

    private var avatarAndNameSection: some View {
        VStack(spacing: 10) {
            Button {
                cycleAvatar()
            } label: {
                ZStack(alignment: .bottomTrailing) {
                    Text(draftProfile.avatarCharacter)
                        .font(.system(size: 28, weight: .semibold, design: .serif))
                        .foregroundStyle(tokens.primary)
                        .frame(width: 80, height: 80)
                        .background(tokens.surfaceVariant, in: Circle())
                        .overlay(
                            Circle()
                                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                        )

                    Image(systemName: "pencil")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(tokens.onPrimary)
                        .frame(width: 28, height: 28)
                        .background(tokens.primary, in: Circle())
                        .overlay(
                            Circle()
                                .strokeBorder(tokens.surface, lineWidth: 2)
                        )
                        .offset(x: 2, y: 2)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("更改頭像")

            Text("點擊更改頭像")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(tokens.onSurfaceVariant)

            VStack(alignment: .leading, spacing: 6) {
                Text("顯示名字")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(tokens.onSurface)

                TextField("輸入希望親友看見的稱呼", text: $draftProfile.displayName)
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurface)
                    .focused($focusedField, equals: .displayName)
                    .submitLabel(.next)
                    .onSubmit {
                        focusedField = .comfortQuote
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                    )
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Section 2: Comfort Quote for Others

    private var comfortQuoteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("給別人的安慰小語")
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(tokens.onSurface)

                Text("當信任的親友打給你時，\n對方的通話畫面會顯示這句溫暖提示。")
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurfaceVariant)
                    .lineSpacing(3)
            }

            TextField("輸入安慰小語", text: $draftProfile.comfortQuote, axis: .vertical)
                .lineLimit(3...5)
                .font(.system(size: 14))
                .foregroundStyle(tokens.onSurface)
                .focused($focusedField, equals: .comfortQuote)
                .submitLabel(.next)
                .onSubmit {
                    focusedField = .callerMoodPrompt
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                )

            FlowLayout(spacing: 6) {
                ForEach(DefaultHelplines.comfortQuotePresets, id: \.label) { preset in
                    Button {
                        draftProfile.comfortQuote = preset.value
                    } label: {
                        Text(preset.label)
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
        }
    }

    // MARK: - Section 2B: Caller Mood Prompt

    private var callerMoodPromptSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("我的來電心情提示")
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(tokens.onSurface)

                Text("當你心情不好打給親友時，\n對方的來電畫面會顯示這段提示文字。")
                    .font(.system(size: 14))
                    .foregroundStyle(tokens.onSurfaceVariant)
                    .lineSpacing(3)
            }

            TextField("輸入來電心情提示", text: $draftProfile.callerMoodPrompt, axis: .vertical)
                .lineLimit(2...4)
                .font(.system(size: 14))
                .foregroundStyle(tokens.onSurface)
                .focused($focusedField, equals: .callerMoodPrompt)
                .submitLabel(.done)
                .onSubmit {
                    focusedField = nil
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                )

            FlowLayout(spacing: 6) {
                ForEach(DefaultHelplines.callerMoodPromptPresets, id: \.label) { preset in
                    Button {
                        draftProfile.callerMoodPrompt = preset.value
                    } label: {
                        Text(preset.label)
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
        }
    }

    // MARK: - Section 3: Appearance Mode

    private var appearanceModeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("顯示模式")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(tokens.onSurface)

            HStack(spacing: 8) {
                appearanceModeButton(
                    title: "淺色模式",
                    symbol: "sun.max.fill",
                    isSelected: !draftProfile.isDarkMode
                ) {
                    setAppearanceMode(isDark: false)
                }

                appearanceModeButton(
                    title: "深色模式",
                    symbol: "moon.fill",
                    isSelected: draftProfile.isDarkMode
                ) {
                    setAppearanceMode(isDark: true)
                }
            }
        }
    }

    private func appearanceModeButton(
        title: String,
        symbol: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(isSelected ? tokens.onSecondaryContainer : tokens.onSurfaceVariant)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                isSelected ? tokens.secondaryContainer : tokens.surfaceContainerLowest,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isSelected ? tokens.secondary : tokens.outlineVariant, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func setAppearanceMode(isDark: Bool) {
        withAnimation(.easeOut(duration: 0.12)) {
            draftProfile.isDarkMode = isDark
            store.userProfile.isDarkMode = isDark
            draftProfile.selectedPalette = .mistTeal
            store.userProfile.selectedPalette = .mistTeal
        }
    }

    // MARK: - Section 4: General Settings

    private var generalSettingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("一般設定")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(tokens.onSurface)

            VStack(spacing: 0) {
                // Ringtone Picker
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("電話鈴聲")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(tokens.onSurface)
                        Text("選擇親友來電時的柔和提示音")
                            .font(.system(size: 14))
                            .foregroundStyle(tokens.onSurfaceVariant)
                    }
                    Spacer(minLength: 8)
                    Picker("電話鈴聲", selection: $draftProfile.ringtone) {
                        ForEach(RingtoneOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(tokens.primary)
                }
                .padding(16)

                Divider().overlay(tokens.outlineVariant)

                // Gentle ringtone toggle
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("溫和來電提示音")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(tokens.onSurface)
                        Text("收到心情來電時使用柔和鈴聲")
                            .font(.system(size: 14))
                            .foregroundStyle(tokens.onSurfaceVariant)
                    }
                    Spacer(minLength: 8)
                    Toggle("", isOn: $draftProfile.gentleRingtoneEnabled)
                        .labelsHidden()
                        .tint(tokens.primary)
                }
                .padding(16)

                Divider().overlay(tokens.outlineVariant)

                // Anonymous hotline history toggle
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("不保留專線通話紀錄")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(tokens.onSurface)
                        Text("保護隱私，撥打 24H 專線後不留紀錄")
                            .font(.system(size: 14))
                            .foregroundStyle(tokens.onSurfaceVariant)
                    }
                    Spacer(minLength: 8)
                    Toggle("", isOn: $draftProfile.anonymousHotlineHistory)
                        .labelsHidden()
                        .tint(tokens.primary)
                }
                .padding(16)
            }
            .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(tokens.outlineVariant, lineWidth: 1)
            )
        }
    }

    // MARK: - Section 5: Experience & Preview

    private var experiencePreviewSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("體驗與畫面預覽")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(tokens.onSurface)

            VStack(spacing: 0) {
                Button {
                    saveProfile(showBanner: false)
                    onPreviewIncomingCall()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("來電顯示預覽（親友視角）")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(tokens.onSurface)
                            Text("查看你撥電話給親友時，對方會看到的來電畫面")
                                .font(.system(size: 14))
                                .foregroundStyle(tokens.onSurfaceVariant)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(tokens.onSurfaceVariant)
                    }
                    .padding(16)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Divider().overlay(tokens.outlineVariant)

                Button {
                    onReplayWelcome()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("重看引導歡迎頁")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(tokens.onSurface)
                            Text("回到初次認識心語 Heartline 的說明畫面")
                                .font(.system(size: 14))
                                .foregroundStyle(tokens.onSurfaceVariant)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(tokens.onSurfaceVariant)
                    }
                    .padding(16)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(tokens.outlineVariant, lineWidth: 1)
            )
        }
    }

    // MARK: - Save Section

    private var saveButtonSection: some View {
        VStack(spacing: 10) {
            if showSavedBanner {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(tokens.primary)
                    Text("個人設定與安慰小語已更新")
                        .font(.system(size: 14))
                        .foregroundStyle(tokens.onSurface)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(tokens.surfaceVariant, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                )
            }

            Button {
                saveProfile(showBanner: true)
            } label: {
                Text("儲存個人設定")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(tokens.onPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(tokens.primary, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Helpers

    private func cycleAvatar() {
        let options = DefaultHelplines.avatarCharacterOptions
        if let index = options.firstIndex(of: draftProfile.avatarCharacter) {
            let nextIndex = (index + 1) % options.count
            draftProfile.avatarCharacter = options[nextIndex]
        } else if let first = options.first {
            draftProfile.avatarCharacter = first
        }
    }

    private func saveProfile(showBanner: Bool) {
        store.userProfile = draftProfile
        if showBanner {
            withAnimation(.easeOut(duration: 0.15)) {
                showSavedBanner = true
            }
        }
    }
}

#Preview {
    ProfileSettingsView(
        onPreviewIncomingCall: {},
        onReplayWelcome: {}
    )
    .environment(ContactStore.previewStore())
}
