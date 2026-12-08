import Foundation
import Observation

/// 統一管理心語 Heartline 的聯絡人、心情狀態、聊天訊息與個人設定
@MainActor
@Observable
final class ContactStore {
    private static let contactsKey = "tw.heartline.contacts.v2"
    private static let seededKey = "tw.heartline.seeded.v2"
    private static let profileKey = "tw.heartline.profile.v2"
    private static let messagesKey = "tw.heartline.messages.v2"
    private static let selectedMoodKey = "tw.heartline.selectedMood.v2"
    private static let onboardingKey = "tw.heartline.onboardingCompleted.v2"

    private let userDefaults: UserDefaults

    var contacts: [SupportContact] = [] {
        didSet { saveContacts() }
    }

    var userProfile: UserProfile = .default {
        didSet { saveProfile() }
    }

    var selectedMood: MoodOption = .feelingLow {
        didSet { userDefaults.set(selectedMood.rawValue, forKey: Self.selectedMoodKey) }
    }

    var chatMessages: [ChatMessage] = [] {
        didSet { saveMessages() }
    }

    var hasCompletedOnboarding: Bool {
        didSet { userDefaults.set(hasCompletedOnboarding, forKey: Self.onboardingKey) }
    }

    var trustedContacts: [SupportContact] {
        contacts.filter { $0.category == .trusted }
    }

    var helplineContacts: [SupportContact] {
        contacts.filter { $0.category == .helpline }
    }

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.hasCompletedOnboarding = userDefaults.bool(forKey: Self.onboardingKey)

        if let rawMood = userDefaults.string(forKey: Self.selectedMoodKey),
           let mood = MoodOption(rawValue: rawMood) {
            self.selectedMood = mood
        }

        if let profileData = userDefaults.data(forKey: Self.profileKey),
           var decodedProfile = try? JSONDecoder().decode(UserProfile.self, from: profileData) {
            decodedProfile.selectedPalette = .mistTeal
            self.userProfile = decodedProfile
        }

        loadOrSeedContacts()
        loadOrSeedMessages()
    }

    static func previewStore(onboarded: Bool = true) -> ContactStore {
        let suiteName = "preview.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defaults.set(onboarded, forKey: onboardingKey)
        return ContactStore(userDefaults: defaults)
    }

    // MARK: - Contacts CRUD

    func addContact(_ contact: SupportContact) {
        if let firstHelplineIndex = contacts.firstIndex(where: { $0.category == .helpline }) {
            contacts.insert(contact, at: firstHelplineIndex)
        } else {
            contacts.append(contact)
        }
    }

    func updateContact(_ updated: SupportContact) {
        guard let index = contacts.firstIndex(where: { $0.id == updated.id }) else { return }
        contacts[index] = updated
    }

    func deleteContact(id: UUID) {
        contacts.removeAll { $0.id == id }
    }

    func markContacted(id: UUID) {
        guard let index = contacts.firstIndex(where: { $0.id == id }) else { return }
        if contacts[index].category == .helpline && userProfile.anonymousHotlineHistory {
            return
        }
        contacts[index].lastContactedAt = Date()
    }

    func alternativeTrustedContact(excluding contactID: UUID) -> SupportContact? {
        trustedContacts.first { $0.id != contactID }
    }

    // MARK: - Chat Messages

    func messages(for contactID: UUID) -> [ChatMessage] {
        chatMessages
            .filter { $0.contactID == contactID }
            .sorted { $0.timestamp < $1.timestamp }
    }

    func lastMessage(for contactID: UUID) -> ChatMessage? {
        messages(for: contactID).last
    }

    func sendMessage(to contactID: UUID, text: String, isFromUser: Bool = true) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let message = ChatMessage(contactID: contactID, text: trimmed, isFromUser: isFromUser)
        chatMessages.append(message)
    }

    // MARK: - Persistence

    private func loadOrSeedContacts() {
        if let data = userDefaults.data(forKey: Self.contactsKey),
           let decoded = try? JSONDecoder().decode([SupportContact].self, from: data) {
            contacts = decoded
            return
        }

        if !userDefaults.bool(forKey: Self.seededKey) {
            contacts = DefaultHelplines.initialTrustedContacts + DefaultHelplines.taiwanPresets
            userDefaults.set(true, forKey: Self.seededKey)
            saveContacts()
        }
    }

    private func loadOrSeedMessages() {
        if let data = userDefaults.data(forKey: Self.messagesKey),
           let decoded = try? JSONDecoder().decode([ChatMessage].self, from: data) {
            chatMessages = decoded
            return
        }

        chatMessages = DefaultHelplines.initialChatMessages
        saveMessages()
    }

    private func saveContacts() {
        guard let encoded = try? JSONEncoder().encode(contacts) else { return }
        userDefaults.set(encoded, forKey: Self.contactsKey)
        userDefaults.set(true, forKey: Self.seededKey)
    }

    private func saveProfile() {
        guard let encoded = try? JSONEncoder().encode(userProfile) else { return }
        userDefaults.set(encoded, forKey: Self.profileKey)
    }

    private func saveMessages() {
        guard let encoded = try? JSONEncoder().encode(chatMessages) else { return }
        userDefaults.set(encoded, forKey: Self.messagesKey)
    }
}
