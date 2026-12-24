//
//  SubmissionResultCard.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI
import DesignSystem

public struct SubmissionResultCard: View {
    private let entries: [SubmittedFieldEntry]
    private let onReset: () -> Void
    @State private var isAppeared: Bool = false

    public init(entries: [SubmittedFieldEntry], onReset: @escaping () -> Void) {
        self.entries = entries
        self.onReset = onReset
    }

    public init(payload: [String: String], onReset: @escaping () -> Void) {
        self.entries = payload.keys.sorted().compactMap { key in
            guard let val = payload[key], !val.isEmpty else { return nil }
            return SubmittedFieldEntry(label: key, value: val)
        }
        self.onReset = onReset
    }

    public var body: some View {
        VStack(spacing: DSSpacing.lg) {
            headerSection
            payloadDetailsList
            
            DSButton(
                "Submit Another Response",
                systemImage: "arrow.counterclockwise",
                style: .primary,
                action: onReset
            )
            .offset(y: isAppeared ? 0 : 14)
            .opacity(isAppeared ? 1 : 0)
            .animation(.easeOut(duration: 0.38).delay(0.28), value: isAppeared)
        }
        .padding(DSSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: DSRadius.lg)
                .fill(DSColors.surface)
                .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.lg)
                .stroke(isAppeared ? DSColors.success.opacity(0.35) : DSColors.border, lineWidth: 1)
                .animation(.easeOut(duration: 0.5).delay(0.2), value: isAppeared)
        )
        .onAppear {
            isAppeared = true
        }
    }

    private var headerSection: some View {
        VStack(spacing: DSSpacing.xs) {
            ZStack {
                Circle()
                    .stroke(DSColors.success.opacity(isAppeared ? 0.3 : 0.0), lineWidth: 3)
                    .scaleEffect(isAppeared ? 1.25 : 0.7)
                    .frame(width: 56, height: 56)
                    .animation(.spring(response: 0.55, dampingFraction: 0.7).delay(0.1), value: isAppeared)

                Circle()
                    .fill(DSColors.success.opacity(0.15))
                    .frame(width: 56, height: 56)
                    .scaleEffect(isAppeared ? 1.0 : 0.3)
                    .animation(.spring(response: 0.45, dampingFraction: 0.65), value: isAppeared)

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 34))
                    .foregroundColor(DSColors.success)
                    .scaleEffect(isAppeared ? 1.0 : 0.2)
                    .rotationEffect(.degrees(isAppeared ? 0 : -35))
                    .animation(.spring(response: 0.5, dampingFraction: 0.62).delay(0.05), value: isAppeared)
            }
            .padding(.bottom, DSSpacing.xxs)

            Text("Submission Received")
                .font(DSTypography.sectionTitle)
                .foregroundColor(DSColors.textPrimary)
                .offset(y: isAppeared ? 0 : 10)
                .opacity(isAppeared ? 1 : 0)
                .animation(.easeOut(duration: 0.35).delay(0.12), value: isAppeared)

            Text("The lead details have been validated and recorded.")
                .font(DSTypography.hint)
                .foregroundColor(DSColors.textSecondary)
                .multilineTextAlignment(.center)
                .offset(y: isAppeared ? 0 : 10)
                .opacity(isAppeared ? 1 : 0)
                .animation(.easeOut(duration: 0.35).delay(0.16), value: isAppeared)
        }
    }

    private var payloadDetailsList: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            ForEach(entries) { entry in
                HStack(alignment: .top, spacing: DSSpacing.md) {
                    Text(entry.label)
                        .font(DSTypography.label)
                        .foregroundColor(DSColors.textSecondary)
                        .frame(minWidth: 110, alignment: .leading)

                    Spacer()

                    Text(displayValue(for: entry.value))
                        .font(DSTypography.body)
                        .foregroundColor(DSColors.textPrimary)
                        .multilineTextAlignment(.trailing)
                }
                .padding(.vertical, DSSpacing.xxs)

                Divider()
                    .background(DSColors.border)
            }
        }
        .padding(.vertical, DSSpacing.xs)
        .offset(y: isAppeared ? 0 : 14)
        .opacity(isAppeared ? 1 : 0)
        .animation(.easeOut(duration: 0.4).delay(0.22), value: isAppeared)
    }

    private func displayValue(for rawValue: String) -> String {
        if rawValue == "true" {
            return "Agreed"
        }
        return rawValue
    }
}
