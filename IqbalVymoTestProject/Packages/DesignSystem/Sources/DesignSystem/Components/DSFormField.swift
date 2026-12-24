//
//  DSFormField.swift
//  DesignSystem
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI

public struct DSFormField<Control: View>: View {
    private let label: String?
    private let isRequired: Bool
    private let isFocused: Bool
    private let hint: String?
    private let error: String?
    private let content: Control

    public init(
        label: String? = nil,
        isRequired: Bool = false,
        isFocused: Bool = false,
        hint: String? = nil,
        error: String? = nil,
        @ViewBuilder content: () -> Control
    ) {
        self.label = label
        self.isRequired = isRequired
        self.isFocused = isFocused
        self.hint = hint
        self.error = error
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            if let label = label, !label.isEmpty {
                labelView(label)
            }

            content

            footerView
        }
    }

    private func labelView(_ text: String) -> some View {
        HStack(spacing: DSSpacing.xxs) {
            Text(text)
                .font(DSTypography.label)
                .foregroundColor(isFocused ? DSColors.accent : DSColors.textPrimary)
                .animation(.easeInOut(duration: 0.2), value: isFocused)

            if isRequired {
                Text("*")
                    .font(DSTypography.label)
                    .foregroundColor(DSColors.error)
                    .accessibilityLabel("required")
            }
        }
    }

    @ViewBuilder
    private var footerView: some View {
        if let error = error, !error.isEmpty {
            HStack(alignment: .center, spacing: DSSpacing.xxs) {
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.system(size: 11))
                Text(error)
                    .font(DSTypography.error)
            }
            .foregroundColor(DSColors.error)
            .transition(.asymmetric(
                insertion: .opacity.combined(with: .move(edge: .top)),
                removal: .opacity
            ))
            .animation(.spring(response: 0.28, dampingFraction: 0.75), value: error)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Error: \(error)")
        } else if let hint = hint, !hint.isEmpty {
            Text(hint)
                .font(DSTypography.hint)
                .foregroundColor(DSColors.textSecondary)
        }
    }
}
