import Foundation

/// 聯絡人類別：區分「信任的人」與「24 小時免費專線」
enum ContactCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case trusted
    case helpline

    var id: String { rawValue }
}

/// 主畫面可快速點選的此刻心情選項
enum MoodOption: String, Codable, CaseIterable, Identifiable, Sendable {
    case feelingLow = "心情低落"
    case anxious = "有點焦慮"
    case lonely = "感到孤單"
    case exhausted = "好累想哭"
    case wantToTalk = "想找人聊聊"

    var id: String { rawValue }
}

/// 支援聯絡人資料模型
struct SupportContact: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var name: String
    var phoneNumber: String
    var relationship: String
    var note: String
    var sendMoodPrompt: Bool
    var serviceHours: String?
    var tollFreeLabel: String?
    var is24Hours: Bool
    var category: ContactCategory
    var isDefaultPreset: Bool
    var presetIdentifier: String?
    var isOnline: Bool
    var lastContactedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        phoneNumber: String,
        relationship: String,
        note: String = "",
        sendMoodPrompt: Bool = true,
        serviceHours: String? = nil,
        tollFreeLabel: String? = nil,
        is24Hours: Bool = false,
        category: ContactCategory = .trusted,
        isDefaultPreset: Bool = false,
        presetIdentifier: String? = nil,
        isOnline: Bool = false,
        lastContactedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.phoneNumber = phoneNumber
        self.relationship = relationship
        self.note = note
        self.sendMoodPrompt = sendMoodPrompt
        self.serviceHours = serviceHours
        self.tollFreeLabel = tollFreeLabel
        self.is24Hours = is24Hours
        self.category = category
        self.isDefaultPreset = isDefaultPreset
        self.presetIdentifier = presetIdentifier
        self.isOnline = isOnline
        self.lastContactedAt = lastContactedAt
    }

    /// 聯絡人副標題（例如：「摯友 · 隨時都能找我」）
    var trustedSubtitle: String {
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedNote.isEmpty {
            return relationship
        }
        return "\(relationship) · \(trimmedNote)"
    }

    /// 頭像顯示單字（如「林雅婷」取「婷」或「雅」，優先取名最後一字或單字）
    var avatarInitial: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "友" }
        if trimmed == "林雅婷" { return "雅" }
        if trimmed == "陳柏翰" { return "翰" }
        if trimmed == "媽媽" { return "媽" }
        if trimmed == "陳小安" { return "安" }
        if trimmed.count >= 3 {
            return String(trimmed.suffix(1))
        }
        return String(trimmed.prefix(1))
    }

    /// 僅保留數字與開頭 `+` 號，供系統撥號或簡訊使用
    var sanitizedDialNumber: String {
        let allowed = CharacterSet(charactersIn: "0123456789+")
        let filtered = phoneNumber.unicodeScalars.filter { allowed.contains($0) }
        return String(String.UnicodeScalarView(filtered))
    }

    /// 系統撥號 URL (`tel://`)
    var phoneURL: URL? {
        let number = sanitizedDialNumber
        guard !number.isEmpty else { return nil }
        return URL(string: "tel://\(number)")
    }

    /// 系統簡訊 URL (`sms:`)
    func messageURL(body: String) -> URL? {
        let number = sanitizedDialNumber
        guard !number.isEmpty else { return nil }
        var components = URLComponents()
        components.scheme = "sms"
        components.path = number
        if !body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            components.queryItems = [URLQueryItem(name: "body", value: body)]
        }
        return components.url
    }
}

/// 文字聊天室訊息模型
struct ChatMessage: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var contactID: UUID
    var text: String
    var isFromUser: Bool
    var timestamp: Date

    init(
        id: UUID = UUID(),
        contactID: UUID,
        text: String,
        isFromUser: Bool,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.contactID = contactID
        self.text = text
        self.isFromUser = isFromUser
        self.timestamp = timestamp
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: timestamp)
    }
}

/// 鈴聲選項
enum RingtoneOption: String, Codable, CaseIterable, Identifiable, Sendable {
    case morningDew = "晨露風鈴"
    case breezePiano = "微風鋼琴"
    case rainNoise = "雨夜白噪聲"
    case vibrateOnly = "僅震動"

    var id: String { rawValue }
}

/// 使用者「關於我」個人設定模型
struct UserProfile: Codable, Hashable, Sendable {
    var displayName: String
    var avatarCharacter: String
    var comfortQuote: String
    var callerMoodPrompt: String
    var selectedPalette: AppThemePalette
    var isDarkMode: Bool
    var ringtone: RingtoneOption
    var gentleRingtoneEnabled: Bool
    var anonymousHotlineHistory: Bool

    private enum CodingKeys: String, CodingKey {
        case displayName
        case avatarCharacter
        case comfortQuote
        case callerMoodPrompt
        case selectedPalette
        case isDarkMode
        case ringtone
        case gentleRingtoneEnabled
        case anonymousHotlineHistory
    }

    init(
        displayName: String,
        avatarCharacter: String,
        comfortQuote: String,
        callerMoodPrompt: String,
        selectedPalette: AppThemePalette,
        isDarkMode: Bool = false,
        ringtone: RingtoneOption,
        gentleRingtoneEnabled: Bool,
        anonymousHotlineHistory: Bool
    ) {
        self.displayName = displayName
        self.avatarCharacter = avatarCharacter
        self.comfortQuote = comfortQuote
        self.callerMoodPrompt = callerMoodPrompt
        self.selectedPalette = selectedPalette
        self.isDarkMode = isDarkMode
        self.ringtone = ringtone
        self.gentleRingtoneEnabled = gentleRingtoneEnabled
        self.anonymousHotlineHistory = anonymousHotlineHistory
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        displayName = try container.decode(String.self, forKey: .displayName)
        avatarCharacter = try container.decode(String.self, forKey: .avatarCharacter)
        comfortQuote = try container.decode(String.self, forKey: .comfortQuote)
        callerMoodPrompt = try container.decode(String.self, forKey: .callerMoodPrompt)
        selectedPalette = .mistTeal
        isDarkMode = try container.decodeIfPresent(Bool.self, forKey: .isDarkMode) ?? false
        ringtone = try container.decode(RingtoneOption.self, forKey: .ringtone)
        gentleRingtoneEnabled = try container.decode(Bool.self, forKey: .gentleRingtoneEnabled)
        anonymousHotlineHistory = try container.decode(Bool.self, forKey: .anonymousHotlineHistory)
    }

    static let `default` = UserProfile(
        displayName: "陳小安",
        avatarCharacter: "安",
        comfortQuote: "「不管發生什麼事，我在這裡，慢慢說沒關係。」",
        callerMoodPrompt: "「我現在心情不太好，方便聽我說說話嗎？」",
        selectedPalette: .mistTeal,
        ringtone: .morningDew,
        gentleRingtoneEnabled: true,
        anonymousHotlineHistory: true
    )
}
