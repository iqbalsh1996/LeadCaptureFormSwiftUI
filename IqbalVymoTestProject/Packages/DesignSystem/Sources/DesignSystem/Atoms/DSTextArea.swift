//
//  DSTextArea.swift
//  DesignSystem
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI

public struct DSTextArea: View {
    @Binding private var text: String
    private let placeholder: String
    private let maxCharacters: Int?
    private let minHeight: CGFloat
    private let isFocused: Bool
    private let hasError: Bool
    private let isEnabled: Bool

    public init(
        text: Binding<String>,
        placeholder: String = "",
        maxCharacters: Int? = nil,
        minHeight: CGFloat = 110,
        isFocused: Bool = false,
        hasError: Bool = false,
        isEnabled: Bool = true
    ) {
        self._text = text
        self.placeholder = placeholder
        self.maxCharacters = maxCharacters
        self.minHeight = minHeight
        self.isFocused = isFocused
        self.hasError = hasError
        self.isEnabled = isEnabled
    }

    public var body: some View {
        VStack(alignment: .trailing, spacing: DSSpacing.xs) {
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(DSTypography.body)
                        .foregroundColor(DSColors.placeholder)
                        .padding(.top, 8)
                        .padding(.leading, 4)
                        .allowsHitTesting(false)
                }

                TextEditor(text: Binding(
                    get: { text },
                    set: { newValue in
                        if let max = maxCharacters, newValue.count > max {
                            text = String(newValue.prefix(max))
                        } else {
                            text = newValue
                        }
                    }
                ))
                .font(DSTypography.body)
                .foregroundColor(isEnabled ? DSColors.textPrimary : DSColors.textMuted)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .disabled(!isEnabled)
                .frame(minHeight: minHeight)
            }

            if let max = maxCharacters {
                Text("\(text.count)/\(max)")
                    .font(DSTypography.caption)
                    .foregroundColor(text.count >= max ? DSColors.error : DSColors.textMuted)
                    .animation(.easeInOut(duration: 0.15), value: text.count)
            }
        }
        .padding(.horizontal, DSSpacing.md)
        .padding(.vertical, DSSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: DSRadius.md)
                .fill(DSColors.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.md)
                .stroke(currentBorderColor, lineWidth: isFocused ? 2 : 1)
        )
        .shadow(
            color: isFocused ? DSColors.accent.opacity(0.18) : (hasError ? DSColors.error.opacity(0.12) : Color.clear),
            radius: isFocused ? 8 : 4,
            x: 0,
            y: isFocused ? 2 : 1
        )
        .scaleEffect(isFocused ? 1.012 : 1.0)
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: isFocused)
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: hasError)
    }

    private var currentBorderColor: Color {
        if hasError {
            return DSColors.borderError
        }
        if isFocused {
            return DSColors.borderFocused
        }
        return DSColors.border
    }
}
