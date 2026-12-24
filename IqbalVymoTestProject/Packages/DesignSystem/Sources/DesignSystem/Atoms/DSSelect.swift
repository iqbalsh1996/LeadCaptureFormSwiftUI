//
//  DSSelect.swift
//  DesignSystem
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

public struct DSSelect: View {
    @Binding private var selection: String
    private let options: [String]
    private let placeholder: String
    private let isFocused: Bool
    private let hasError: Bool
    private let isEnabled: Bool
    private let onSelectionChange: ((String) -> Void)?

    public init(
        selection: Binding<String>,
        options: [String],
        placeholder: String = "Select an option",
        isFocused: Bool = false,
        hasError: Bool = false,
        isEnabled: Bool = true,
        onSelectionChange: ((String) -> Void)? = nil
    ) {
        self._selection = selection
        self.options = options
        self.placeholder = placeholder
        self.isFocused = isFocused
        self.hasError = hasError
        self.isEnabled = isEnabled
        self.onSelectionChange = onSelectionChange
    }

    public var body: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button(action: {
                    #if canImport(UIKit)
                    UISelectionFeedbackGenerator().selectionChanged()
                    #endif
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                        selection = option
                    }
                    onSelectionChange?(option)
                }) {
                    HStack {
                        Text(option)
                        if option == selection {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack {
                Text(displayText)
                    .font(DSTypography.body)
                    .foregroundColor(textColor)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(isFocused ? DSColors.accent : DSColors.textMuted)
            }
            .padding(.horizontal, DSSpacing.md)
            .padding(.vertical, DSSpacing.sm)
            .frame(minHeight: 48)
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
        }
        .disabled(!isEnabled)
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: isFocused)
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: hasError)
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: selection)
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

    private var displayText: String {
        selection.isEmpty ? placeholder : selection
    }

    private var textColor: Color {
        if !isEnabled {
            return DSColors.textMuted
        }
        return selection.isEmpty ? DSColors.placeholder : DSColors.textPrimary
    }
}
