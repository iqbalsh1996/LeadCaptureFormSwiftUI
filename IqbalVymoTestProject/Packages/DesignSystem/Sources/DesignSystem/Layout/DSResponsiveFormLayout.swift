//
//  DSResponsiveFormLayout.swift
//  DesignSystem
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI

public enum DSColumnSpan: Equatable {
    case half
    case full
}

public struct DSResponsiveFormLayout<Content: View>: View {
    private let content: (Bool) -> Content

    public init(@ViewBuilder content: @escaping (Bool) -> Content) {
        self.content = content
    }

    public var body: some View {
        GeometryReader { proxy in
            let isRegularWidth = proxy.size.width >= DSBreakpoints.twoColumnMinWidth

            ScrollView {
                VStack(spacing: DSSpacing.lg) {
                    content(isRegularWidth)
                }
                .frame(maxWidth: isRegularWidth ? DSBreakpoints.maxFormContentWidth : .infinity)
                .padding(.horizontal, isRegularWidth ? DSSpacing.xl : DSSpacing.md)
                .padding(.vertical, DSSpacing.md)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }
}
