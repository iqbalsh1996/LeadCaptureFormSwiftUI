//
//  DSTextInput.swift
//  DesignSystem
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

public enum DSKeyboardType {
    case `default`
    case emailAddress
    case phonePad
    case numberPad
}

public enum DSAutofillType {
    case none
    case name
    case emailAddress
    case telephoneNumber
}

public struct DSTextInput: View {
    @Binding private var text: String
    private let placeholder: String
    private let maxCharacters: Int?
    private let onlyDigits: Bool
    private let isFocused: Bool
    private let hasError: Bool
    private let isEnabled: Bool
    private let keyboard: DSKeyboardType
    private let autofill: DSAutofillType
    private let disableAutocorrection: Bool
    private let onCommit: (() -> Void)?

    public init(
        text: Binding<String>,
        placeholder: String = "",
        maxCharacters: Int? = nil,
        onlyDigits: Bool = false,
        isFocused: Bool = false,
        hasError: Bool = false,
        isEnabled: Bool = true,
        keyboard: DSKeyboardType = .default,
        autofill: DSAutofillType = .none,
        disableAutocorrection: Bool = false,
        onCommit: (() -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.maxCharacters = maxCharacters
        self.onlyDigits = onlyDigits
        self.isFocused = isFocused
        self.hasError = hasError
        self.isEnabled = isEnabled
        self.keyboard = keyboard
        self.autofill = autofill
        self.disableAutocorrection = disableAutocorrection
        self.onCommit = onCommit
    }

    private var sanitizedTextBinding: Binding<String> {
        Binding(
            get: { text },
            set: { newValue in
                var processed = newValue
                if onlyDigits {
                    processed = processed.filter { $0.isNumber }
                }
                if let max = maxCharacters {
                    if processed.count > max {
                        #if canImport(UIKit)
                        let generator = UIImpactFeedbackGenerator(style: .rigid)
                        generator.impactOccurred()
                        #endif
                        processed = String(processed.prefix(max))
                    } else if processed.count == max && text.count != max {
                        #if canImport(UIKit)
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                        #endif
                    }
                }
                text = processed
            }
        )
    }

    public var body: some View {
        HStack(spacing: DSSpacing.xs) {
            configuredTextField
                .font(DSTypography.body)
                .foregroundColor(isEnabled ? DSColors.textPrimary : DSColors.textMuted)
                .autocorrectionDisabled(disableAutocorrection)
                .disabled(!isEnabled)
                .onSubmit {
                    onCommit?()
                }

            if let max = maxCharacters {
                if text.count == max {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(DSColors.success)
                        .transition(.scale.combined(with: .opacity))
                } else if isFocused && !text.isEmpty {
                    Text("\(text.count)/\(max)")
                        .font(DSTypography.caption)
                        .foregroundColor(DSColors.textMuted)
                        .transition(.opacity)
                }
            }

            if !text.isEmpty && isEnabled {
                Button(action: {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                        text = ""
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(DSColors.textMuted)
                        .font(.system(size: 15))
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
                .accessibilityLabel("Clear text")
            }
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
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: isFocused)
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: hasError)
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: text.count == maxCharacters)
    }

    @ViewBuilder
    private var configuredTextField: some View {
        #if os(iOS)
        TextField(placeholder, text: sanitizedTextBinding)
            .keyboardType(uiKeyboardType)
            .textContentType(uiTextContentType)
            .textInputAutocapitalization(textCapitalization)
        #else
        TextField(placeholder, text: sanitizedTextBinding)
        #endif
    }

    #if os(iOS)
    private var uiKeyboardType: UIKeyboardType {
        switch keyboard {
        case .default:
            return .default
        case .emailAddress:
            return .emailAddress
        case .phonePad:
            return .phonePad
        case .numberPad:
            return .numberPad
        }
    }

    private var uiTextContentType: UITextContentType? {
        switch autofill {
        case .none:
            return nil
        case .name:
            return .name
        case .emailAddress:
            return .emailAddress
        case .telephoneNumber:
            return .telephoneNumber
        }
    }

    private var textCapitalization: TextInputAutocapitalization? {
        switch keyboard {
        case .emailAddress, .phonePad, .numberPad:
            return .never
        case .default:
            return .words
        }
    }
    #endif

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
