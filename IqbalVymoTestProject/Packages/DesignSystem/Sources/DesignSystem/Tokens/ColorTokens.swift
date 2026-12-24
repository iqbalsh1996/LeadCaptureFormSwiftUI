//
//  ColorTokens.swift
//  DesignSystem
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

public enum DSColors {
    public static let accent = Color(
        light: Color(red: 0.10, green: 0.38, blue: 0.92),
        dark: Color(red: 0.25, green: 0.52, blue: 0.96)
    )
    
    public static let accentSubtle = Color(
        light: Color(red: 0.93, green: 0.96, blue: 1.00),
        dark: Color(red: 0.12, green: 0.18, blue: 0.28)
    )
    
    #if canImport(UIKit)
    public static let background = Color(uiColor: .systemGroupedBackground)
    public static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    public static let elevatedSurface = Color(uiColor: .tertiarySystemGroupedBackground)
    public static let textPrimary = Color(uiColor: .label)
    public static let textSecondary = Color(uiColor: .secondaryLabel)
    public static let textMuted = Color(uiColor: .tertiaryLabel)
    public static let placeholder = Color(uiColor: .placeholderText)
    public static let border = Color(uiColor: .separator)
    public static let error = Color(uiColor: .systemRed)
    public static let success = Color(uiColor: .systemGreen)
    #else
    public static let background = Color(white: 0.96)
    public static let surface = Color.white
    public static let elevatedSurface = Color(white: 0.98)
    public static let textPrimary = Color.primary
    public static let textSecondary = Color.secondary
    public static let textMuted = Color.gray
    public static let placeholder = Color.gray.opacity(0.6)
    public static let border = Color.gray.opacity(0.3)
    public static let error = Color.red
    public static let success = Color.green
    #endif

    public static let borderFocused = accent
    public static let borderError = error

    public static let errorSubtle = Color(
        light: Color(red: 0.99, green: 0.93, blue: 0.93),
        dark: Color(red: 0.30, green: 0.10, blue: 0.10)
    )
}

extension Color {
    init(light: Color, dark: Color) {
        #if canImport(UIKit)
        self.init(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
        })
        #else
        self = light
        #endif
    }
}
