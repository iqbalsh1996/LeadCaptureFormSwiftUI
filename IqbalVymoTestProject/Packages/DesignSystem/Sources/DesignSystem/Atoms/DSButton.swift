//
//  DSButton.swift
//  DesignSystem
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

public enum DSButtonStyle {
    case primary
    case secondary
}

public struct DSButton: View {
    private let title: String
    private let systemImage: String?
    private let style: DSButtonStyle
    private let isLoading: Bool
    private let isEnabled: Bool
    private let isFullWidth: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        style: DSButtonStyle = .primary,
        isLoading: Bool = false,
        isEnabled: Bool = true,
        isFullWidth: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.isLoading = isLoading
        self.isEnabled = isEnabled
        self.isFullWidth = isFullWidth
        self.action = action
    }

    public var body: some View {
        Button(action: handleAction) {
            HStack(spacing: DSSpacing.xs) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: foregroundColor))
                        .scaleEffect(0.9)
                } else if let systemImage = systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                }

                Text(title)
                    .font(DSTypography.button)
            }
            .foregroundColor(foregroundColor)
            .padding(.horizontal, DSSpacing.lg)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(height: 50)
            .background(backgroundView)
            .cornerRadius(DSRadius.md)
        }
        .buttonStyle(DSScaleButtonStyle(isEnabled: isEnabled && !isLoading))
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
    }

    private func handleAction() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        #endif
        action()
    }

    private var foregroundColor: Color {
        guard isEnabled && !isLoading else {
            return style == .primary ? .white.opacity(0.8) : DSColors.textMuted
        }
        switch style {
        case .primary:
            return .white
        case .secondary:
            return DSColors.accent
        }
    }

    @ViewBuilder
    private var backgroundView: some View {
        if !isEnabled {
            Color.gray.opacity(0.3)
        } else {
            switch style {
            case .primary:
                DSColors.accent
            case .secondary:
                RoundedRectangle(cornerRadius: DSRadius.md)
                    .fill(DSColors.accentSubtle)
                    .overlay(
                        RoundedRectangle(cornerRadius: DSRadius.md)
                            .stroke(DSColors.accent, lineWidth: 1)
                    )
            }
        }
    }
}

private struct DSScaleButtonStyle: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && isEnabled ? 0.96 : 1.0)
            .opacity(configuration.isPressed && isEnabled ? 0.88 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.65), value: configuration.isPressed)
    }
}
