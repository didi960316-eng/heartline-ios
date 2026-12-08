import Foundation

/// 心語 Heartline 預設聯絡人、台灣 24 小時專線與文字範本資料
enum DefaultHelplines {
    static let yaTingID = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    static let boHanID = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
    static let momID = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!

    /// 預設信任聯絡人（對應設計稿 _1 與 _10）
    static let initialTrustedContacts: [SupportContact] = [
        SupportContact(
            id: yaTingID,
            name: "林雅婷",
            phoneNumber: "0912-345-678",
            relationship: "摯友",
            note: "隨時都能找我",
            sendMoodPrompt: true,
            category: .trusted,
            isOnline: true
        ),
        SupportContact(
            id: boHanID,
            name: "陳柏翰",
            phoneNumber: "0928-765-432",
            relationship: "哥哥",
            note: "晚上都會接電話",
            sendMoodPrompt: true,
            category: .trusted,
            isOnline: false
        ),
        SupportContact(
            id: momID,
            name: "媽媽",
            phoneNumber: "0933-210-987",
            relationship: "家人",
            note: "想說話就打給媽",
            sendMoodPrompt: true,
            category: .trusted,
            isOnline: false
        )
    ]

    /// 台灣免費支持專線（對應設計稿 _1 與 _6）
    static let taiwanPresets: [SupportContact] = [
        SupportContact(
            name: "安心專線",
            phoneNumber: "1925",
            relationship: "衛福部自殺防治諮詢專線",
            note: "24H 免費自殺防治諮詢",
            sendMoodPrompt: false,
            serviceHours: "24 小時全年無休",
            tollFreeLabel: "24H 免付費",
            is24Hours: true,
            category: .helpline,
            isDefaultPreset: true,
            presetIdentifier: "tw_1925"
        ),
        SupportContact(
            name: "張老師專線",
            phoneNumber: "1980",
            relationship: "心理輔導與情緒支持協談",
            note: "心理輔導與情緒支持協談",
            sendMoodPrompt: false,
            serviceHours: "分時段專人協談",
            tollFreeLabel: "免付費",
            is24Hours: false,
            category: .helpline,
            isDefaultPreset: true,
            presetIdentifier: "tw_1980"
        ),
        SupportContact(
            name: "生命線協談專線",
            phoneNumber: "1995",
            relationship: "台灣生命線協會 24 小時守護",
            note: "台灣生命線協會 24 小時守護",
            sendMoodPrompt: false,
            serviceHours: "24 小時全年無休",
            tollFreeLabel: "24H 免付費",
            is24Hours: true,
            category: .helpline,
            isDefaultPreset: true,
            presetIdentifier: "tw_1995"
        )
    ]

    /// 預設聊天紀錄（對應設計稿 _8 與 _10）
    static var initialChatMessages: [ChatMessage] {
        let now = Date()
        return [
            ChatMessage(
                contactID: yaTingID,
                text: "我看到你的心情提示了，現在方便說說發生什麼事嗎？我都在。",
                isFromUser: false,
                timestamp: now.addingTimeInterval(-3600)
            ),
            ChatMessage(
                contactID: yaTingID,
                text: "今天壓力真的好大，有點喘不過氣，一時不知道該怎麼開口。",
                isFromUser: true,
                timestamp: now.addingTimeInterval(-3540)
            ),
            ChatMessage(
                contactID: yaTingID,
                text: "辛苦了，不用急著整理思緒。想直接講電話，或是用打字的慢慢說都可以。",
                isFromUser: false,
                timestamp: now.addingTimeInterval(-3480)
            ),
            ChatMessage(
                contactID: boHanID,
                text: "下班了，有需要隨時傳訊息給我。",
                isFromUser: false,
                timestamp: now.addingTimeInterval(-86400)
            ),
            ChatMessage(
                contactID: momID,
                text: "記得吃飯，想說話就傳給媽。",
                isFromUser: false,
                timestamp: now.addingTimeInterval(-86400 * 3)
            )
        ]
    }

    static let relationshipOptions = ["摯友", "家人", "伴侶", "諮商師", "同事", "其他"]

    static let avatarCharacterOptions = ["安", "心", "陳", "暖"]

    static let comfortQuotePresets: [(label: String, value: String)] = [
        ("我在聽，不用急著解釋", "「我在聽，不用急著解釋。」"),
        ("今天辛苦了，隨時打給我", "「今天辛苦了，隨時都可以打給我。」")
    ]

    static let callerMoodPromptPresets: [(label: String, value: String)] = [
        ("今天有點累，想找人聊聊", "「今天有點累，想找人聊聊。」"),
        ("需要一個安靜傾聽的人", "「現在需要一個安靜傾聽的人。」")
    ]

    static let quickThankYouNotes = [
        "謝謝你聽我說",
        "有你在真好",
        "好多了，晚點聊"
    ]

    static let quickChatReplies = [
        "想打電話給你",
        "謝謝你陪我"
    ]
}
