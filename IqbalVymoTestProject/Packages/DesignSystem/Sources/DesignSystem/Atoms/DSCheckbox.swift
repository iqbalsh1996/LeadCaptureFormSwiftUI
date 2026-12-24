//
//  DSCheckbox.swift
//  DesignSystem
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

public struct DSCheckbox: View {
    @Binding private var isChecked: Bool
    private let label: String
    private let hasError: Bool
    private let isEnabled: Bool
    private let onToggle: ((Bool) -> Void)?

    public init(
        isChecked: Binding<Bool>,
        label: String,
        hasError: Bool = false,
        isEnabled: Bool = true,
        onToggle: ((Bool) -> Void)? = nil
    ) {
        self._isChecked = isChecked
        self.label = label
        self.hasError = hasError
        self.isEnabled = isEnabled
        self.onToggle = onToggle
    }

    public var body: some View {
        Button(action: toggleState) {
            HStack(alignment: .top, spacing: DSSpacing.sm) {
                checkboxIcon
                    .padding(.top, 2)

                Text(label)
                    .font(DSTypography.body)
                    .foregroundColor(isEnabled ? DSColors.textPrimary : DSColors.textMuted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
        .accessibilityValue(isChecked ? "Checked" : "Unchecked")
        .accessibilityAddTraits([.isButton, isChecked ? .isSelected : []])
    }

    private var checkboxIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DSRadius.sm)
                .stroke(iconBorderColor, lineWidth: isChecked ? 0 : 1.5)
                .background(
                    RoundedRectangle(cornerRadius: DSRadius.sm)
                        .fill(isChecked ? DSColors.accent : DSColors.surface)
                )

            if isChecked {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .transition(.scale(scale: 0.5).combined(with: .opacity))
            }
        }
        .frame(width: 22, height: 22)
        .scaleEffect(isChecked ? 1.08 : 1.0)
        .shadow(
            color: isChecked ? DSColors.accent.opacity(0.32) : (hasError ? DSColors.error.opacity(0.2) : Color.clear),
            radius: isChecked ? 6 : 3,
            x: 0,
            y: 1
        )
        .animation(.spring(response: 0.28, dampingFraction: 0.65), value: isChecked)
        .animation(.spring(response: 0.28, dampingFraction: 0.75), value: hasError)
    }

    private var iconBorderColor: Color {
        if hasError {
            return DSColors.borderError
        }
        return DSColors.border
    }

    private func toggleState() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        #endif

        isChecked.toggle()
        onToggle?(isChecked)
    }
}
