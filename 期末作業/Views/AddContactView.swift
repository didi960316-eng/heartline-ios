import SwiftUI

/// _2 新增／編輯信任聯絡人 — 心語 Heartline
struct AddContactView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(ContactStore.self) private var store

    let existingContact: SupportContact?
    let onSaved: ((SupportContact) -> Void)?

    @State private var name: String
    @State private var phoneNumber: String
    @State private var selectedRelation: String
    @State private var note: String
    @State private var sendMoodPrompt: Bool
    @State private var savedBannerText: String?
    @FocusState private var focusedField: InputField?

    private enum InputField: Hashable {
        case name
        case phone
        case note
    }

    init(existingContact: SupportContact? = nil, onSaved: ((SupportContact) -> Void)? = nil) {
        self.existingContact = existingContact
        self.onSaved = onSaved
        _name = State(initialValue: existingContact?.name ?? "")
        _phoneNumber = State(initialValue: existingContact?.phoneNumber ?? "")
        _selectedRelation = State(initialValue: existingContact?.relationship ?? "摯友")
        _note = State(initialValue: existingContact?.note ?? "")
        _sendMoodPrompt = State(initialValue: existingContact?.sendMoodPrompt ?? true)
    }

    private var tokens: HeartlineTokens {
        HeartlineTokens(colorScheme: colorScheme, palette: store.userProfile.selectedPalette)
    }

    private var isValid: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = CharacterSet(charactersIn: "0123456789+")
        let digits = phoneNumber.unicodeScalars.filter { allowed.contains($0) }
        return !trimmedName.isEmpty && !digits.isEmpty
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
                    Text(existingContact == nil ? "新增信任聯絡人" : "編輯信任聯絡人")
                        .font(.system(size: 18, weight: .semibold, design: .serif))
                        .foregroundStyle(tokens.onSurface)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Intro
                        VStack(alignment: .leading, spacing: 6) {
                            Text(existingContact == nil ? "你想加入誰？" : "調整聯絡人資訊")
                                .font(.system(size: 28, weight: .semibold, design: .serif))
                                .foregroundStyle(tokens.onSurface)

                            Text("只有你主動撥出時，對方才會收到心情提示，\n平時不會有任何打擾。")
                                .font(.system(size: 14))
                                .foregroundStyle(tokens.onSurfaceVariant)
                                .lineSpacing(3)
                        }
                        .padding(.top, 4)

                        // Name Field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("稱呼或姓名")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(tokens.onSurface)

                            TextField("例如：小安、林雅婷", text: $name)
                                .font(.system(size: 14))
                                .foregroundStyle(tokens.onSurface)
                                .focused($focusedField, equals: .name)
                                .submitLabel(.next)
                                .onSubmit {
                                    focusedField = .phone
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                                )
                        }

                        // Phone Field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("電話號碼")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(tokens.onSurface)

                            TextField("0912-345-678", text: $phoneNumber)
                                .font(.system(size: 14, weight: .medium, design: .monospaced))
                                .monospacedDigit()
                                #if os(iOS)
                                .keyboardType(.phonePad)
                                #endif
                                .foregroundStyle(tokens.onSurface)
                                .focused($focusedField, equals: .phone)
                                .submitLabel(.next)
                                .onSubmit {
                                    focusedField = .note
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(tokens.surfaceContainerLowest, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                                )
                        }

                        // Relationship Chips
                        VStack(alignment: .leading, spacing: 10) {
                            Text("你們的關係")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(tokens.onSurface)

                            FlowLayout(spacing: 8) {
                                ForEach(DefaultHelplines.relationshipOptions, id: \.self) { relation in
                                    let isSelected = selectedRelation == relation
                                    Button {
                                        withAnimation(.easeOut(duration: 0.12)) {
                                            selectedRelation = relation
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            if isSelected {
                                                Image(systemName: "checkmark")
                                                    .font(.system(size: 12, weight: .semibold))
                                            }
                                            Text(relation)
                                                .font(.system(size: 12, weight: .medium))
                                        }
                                        .foregroundStyle(isSelected ? tokens.onSecondaryContainer : tokens.onSurfaceVariant)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            isSelected ? tokens.secondaryContainer : tokens.surfaceContainerLowest,
                                            in: Capsule()
                                        )
                                        .overlay(
                                            Capsule()
                                                .strokeBorder(
                                                    isSelected ? tokens.secondary : tokens.outlineVariant,
                                                    lineWidth: 1
                                                )
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // Gentle Note Field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("給自己的安心備註（選填）")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(tokens.onSurface)

                            TextField("例如：下班後都可以打給他、知道我最近壓力大", text: $note)
                                .font(.system(size: 14))
                                .foregroundStyle(tokens.onSurface)
                                .focused($focusedField, equals: .note)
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
                        }

                        // Mood Signal Toggle Card
                        HStack(alignment: .center, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("撥號時附帶心情提示")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(tokens.onSurface)

                                Text("讓對方在接起電話前就知道你現在心情低落，需要找人談談。")
                                    .font(.system(size: 14))
                                    .foregroundStyle(tokens.onSurfaceVariant)
                                    .lineSpacing(3)
                            }

                            Spacer(minLength: 8)

                            Toggle("", isOn: $sendMoodPrompt)
                                .labelsHidden()
                                .tint(tokens.primary)
                        }
                        .padding(16)
                        .background(tokens.surfaceContainerLow, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }

                // Submit Area
                VStack(spacing: 10) {
                    if let banner = savedBannerText {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(tokens.primary)
                            Text(banner)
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
                        saveContact()
                    } label: {
                        Text("儲存信任聯絡人")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(tokens.onPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                isValid ? tokens.primary : tokens.primary.opacity(0.4),
                                in: Capsule()
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(!isValid)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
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
            focusedField = .name
        }
    }

    private func saveContact() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPhone = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        let contact = SupportContact(
            id: existingContact?.id ?? UUID(),
            name: trimmedName,
            phoneNumber: trimmedPhone,
            relationship: selectedRelation,
            note: trimmedNote,
            sendMoodPrompt: sendMoodPrompt,
            serviceHours: existingContact?.serviceHours,
            tollFreeLabel: existingContact?.tollFreeLabel,
            is24Hours: existingContact?.is24Hours ?? false,
            category: existingContact?.category ?? .trusted,
            isDefaultPreset: existingContact?.isDefaultPreset ?? false,
            presetIdentifier: existingContact?.presetIdentifier,
            isOnline: existingContact?.isOnline ?? true,
            lastContactedAt: existingContact?.lastContactedAt
        )

        if existingContact == nil {
            store.addContact(contact)
            savedBannerText = "已將「\(trimmedName)（\(selectedRelation)）」加入信任聯絡人"
        } else {
            store.updateContact(contact)
            savedBannerText = "已更新「\(trimmedName)」的聯絡資料"
        }

        onSaved?(contact)

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(550))
            dismiss()
        }
    }
}

#Preview {
    AddContactView()
        .environment(ContactStore.previewStore())
}
