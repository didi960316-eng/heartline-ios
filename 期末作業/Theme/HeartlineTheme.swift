import SwiftUI

/// 可在「關於我」設定頁面切換的主題配色方案
enum AppThemePalette: String, Codable, CaseIterable, Identifiable, Sendable {
    case mistTeal
    case warmTerracotta
    case quietWood
    case calmNight

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .mistTeal:
            return "霧青深海"
        case .warmTerracotta:
            return "暖陽陶土"
        case .quietWood:
            return "靜謐木質"
        case .calmNight:
            return "沉靜夜霧"
        }
    }

    var swatchColor: Color {
        switch self {
        case .mistTeal:
            return Color(hex: 0x004541)
        case .warmTerracotta:
            return Color(hex: 0x9A442D)
        case .quietWood:
            return Color(hex: 0x612F1A)
        case .calmNight:
            return Color(hex: 0x2C3132)
        }
    }
}

/// 心語 Heartline 設計系統語意色彩與表面層級
struct HeartlineTokens: Sendable {
    let colorScheme: ColorScheme
    let palette: AppThemePalette

    private var isDark: Bool { colorScheme == .dark }

    var accent: Color { Color(hex: 0xE07A5F) }

    var primary: Color {
        if isDark {
            switch palette {
            case .mistTeal: return Color(hex: 0x8FD3CC)
            case .warmTerracotta: return Color(hex: 0xFFB4A1)
            case .quietWood: return Color(hex: 0xFFB59A)
            case .calmNight: return Color(hex: 0xB8C7C6)
            }
        } else {
            return palette.swatchColor
        }
    }

    var onPrimary: Color {
        if isDark {
            switch palette {
            case .mistTeal: return Color(hex: 0x003734)
            case .warmTerracotta: return Color(hex: 0x5D1805)
            case .quietWood: return Color(hex: 0x51230F)
            case .calmNight: return Color(hex: 0x181C1D)
            }
        } else {
            return .white
        }
    }

    var primaryContainer: Color {
        switch palette {
        case .mistTeal: return Color(hex: 0x115E59)
        case .warmTerracotta: return Color(hex: 0x7F301B)
        case .quietWood: return Color(hex: 0x7D452F)
        case .calmNight: return Color(hex: 0x3F4947)
        }
    }

    var onPrimaryContainer: Color {
        switch palette {
        case .mistTeal: return Color(hex: 0x91D5CE)
        case .warmTerracotta: return Color(hex: 0xFFDBD2)
        case .quietWood: return Color(hex: 0xFFB89E)
        case .calmNight: return Color(hex: 0xDAE5E2)
        }
    }

    var secondary: Color {
        isDark ? Color(hex: 0xFFB4A1) : Color(hex: 0x9A442D)
    }

    var onSecondary: Color {
        isDark ? Color(hex: 0x5D1805) : .white
    }

    var secondaryContainer: Color {
        isDark ? Color(hex: 0x7F301B) : Color(hex: 0xFFDBD2)
    }

    var onSecondaryContainer: Color {
        isDark ? Color(hex: 0xFFA087) : Color(hex: 0x742814)
    }

    var error: Color {
        isDark ? Color(hex: 0xFFB4AB) : Color(hex: 0xBA1A1A)
    }

    var onError: Color {
        isDark ? Color(hex: 0x690005) : .white
    }

    var errorContainer: Color {
        isDark ? Color(hex: 0x93000A) : Color(hex: 0xFFDAD6)
    }

    var onErrorContainer: Color {
        isDark ? Color(hex: 0xFFDAD6) : Color(hex: 0x93000A)
    }

    var surface: Color {
        isDark ? Color(hex: 0x0F1415) : Color(hex: 0xF6FAFA)
    }

    var surfaceContainerLowest: Color {
        isDark ? Color(hex: 0x0A0F0F) : .white
    }

    var surfaceContainerLow: Color {
        isDark ? Color(hex: 0x181C1D) : Color(hex: 0xF0F4F4)
    }

    var surfaceContainer: Color {
        isDark ? Color(hex: 0x1C2021) : Color(hex: 0xEBEFEF)
    }

    var surfaceContainerHigh: Color {
        isDark ? Color(hex: 0x262B2B) : Color(hex: 0xE5E9E9)
    }

    var surfaceVariant: Color {
        isDark ? Color(hex: 0x3F4947) : Color(hex: 0xDAE5E2)
    }

    var onSurface: Color {
        isDark ? Color(hex: 0xDFE3E3) : Color(hex: 0x181C1D)
    }

    var onSurfaceVariant: Color {
        isDark ? Color(hex: 0xBEC9C7) : Color(hex: 0x3F4947)
    }

    var outline: Color {
        isDark ? Color(hex: 0x899391) : Color(hex: 0x6F7977)
    }

    var outlineVariant: Color {
        isDark ? Color(hex: 0x3F4947) : Color(hex: 0xBEC9C7)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

/// 支援自動換行的標籤排列容器（用於心情標籤、關係標籤、快速回覆與感謝語）
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 360
        let rows = computeRows(maxWidth: maxWidth, subviews: subviews)
        var totalHeight: CGFloat = 0
        for (index, row) in rows.enumerated() {
            let rowHeight = row.map(\.size.height).max() ?? 0
            totalHeight += rowHeight
            if index < rows.count - 1 {
                totalHeight += spacing
            }
        }
        return CGSize(width: maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(maxWidth: bounds.width, subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = row.map(\.size.height).max() ?? 0
            for item in row {
                item.subview.place(
                    at: CGPoint(x: x, y: y + (rowHeight - item.size.height) / 2),
                    proposal: ProposedViewSize(item.size)
                )
                x += item.size.width + spacing
            }
            y += rowHeight + spacing
        }
    }

    private func computeRows(maxWidth: CGFloat, subviews: Subviews) -> [[(subview: LayoutSubview, size: CGSize)]] {
        var rows: [[(subview: LayoutSubview, size: CGSize)]] = []
        var currentRow: [(subview: LayoutSubview, size: CGSize)] = []
        var currentX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if !currentRow.isEmpty && currentX + size.width > maxWidth {
                rows.append(currentRow)
                currentRow = [(subview, size)]
                currentX = size.width + spacing
            } else {
                currentRow.append((subview, size))
                currentX += size.width + spacing
            }
        }
        if !currentRow.isEmpty {
            rows.append(currentRow)
        }
        return rows
    }
}

/// 統一的圓形返回按鈕元件
struct HeartlineBackButton: View {
    let tokens: HeartlineTokens
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.backward")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tokens.onSurface)
                .frame(width: 40, height: 40)
                .background(tokens.surfaceContainerLowest, in: Circle())
                .overlay(
                    Circle()
                        .strokeBorder(tokens.outlineVariant, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("返回")
    }
}

/// 統一的心語品牌標誌
struct HeartlineBrandMark: View {
    let tokens: HeartlineTokens

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "heart.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tokens.onPrimary)
                .frame(width: 32, height: 32)
                .background(tokens.primary, in: Circle())

            Text("心語")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(tokens.onSurface)
        }
    }
}
