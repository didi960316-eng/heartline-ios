# 心語 Heartline

心語 Heartline 是一個以「在需要的時候，溫柔地連結到重要的人」為核心的 iOS 支援聯絡 App。使用者可以整理信任的聯絡人、查看心理援助專線、傳送訊息，並透過清楚而安心的介面開始或管理通話。

## 功能

- 初次使用引導與快速進入首頁
- 管理信任聯絡人：新增、編輯與刪除
- 內建台灣心理援助與 24 小時專線資料
- 依照當下心情選擇適合的聯絡方式
- 與聯絡人進行文字聊天
- 完整的撥號流程：撥號中、通話中、縮小通話、未接來電與通話摘要
- 個人檔案、安慰文字、鈴聲、深色模式與隱私設定
- 使用 UserDefaults 儲存聯絡人、聊天訊息與個人設定

## 技術

- Swift
- SwiftUI
- Observation（`@Observable`）
- NavigationStack 與 full-screen modal navigation
- UserDefaults 與 Codable 本地資料儲存
- Xcode project

## 執行需求

- macOS
- Xcode 15 或更新版本
- 支援 SwiftUI 與 Observation 的 iOS 模擬器或實體裝置

## 開始使用

1. 下載或 clone 此 repository。
2. 使用 Xcode 開啟 `期末作業.xcodeproj`。
3. 選擇 iOS Simulator 或已連接的 iPhone。
4. 按下 Run（⌘R）建置並執行。

App 第一次啟動時會顯示使用引導，並自動建立預設的信任聯絡人、援助專線與示範聊天訊息。

## 專案結構

```text
期末作業/
├── Models/       資料模型與預設資料
├── Stores/       聯絡人、聊天與設定的狀態及儲存管理
├── Theme/        App 色彩與視覺主題
├── Views/        SwiftUI 畫面與通話流程
├── Assets.xcassets
├── ContentView.swift
└── MyApp.swift
```

## 隱私與安全提醒

本專案目前是本地端展示原型，資料儲存在裝置的 UserDefaults，尚未連接後端、帳號系統或真正的即時通訊服務。通話與簡訊功能會交由系統處理，實際可用性取決於裝置、SIM 卡與系統權限。

如果你正處於危急情況，請立即聯絡當地緊急服務或可信任的人；App 內的專線資訊也應以服務提供者最新公告為準。

## 授權

此專案目前未指定開源授權。若要公開發布，建議依需求新增 MIT、Apache-2.0 或其他適合的 LICENSE。
