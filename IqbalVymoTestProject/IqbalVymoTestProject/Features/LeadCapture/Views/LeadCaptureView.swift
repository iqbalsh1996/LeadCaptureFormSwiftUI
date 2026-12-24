//
//  LeadCaptureView.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI
import DesignSystem

public struct LeadCaptureView: View {
    @StateObject private var viewModel: LeadCaptureViewModel
    @FocusState private var focusedField: String?
    @State private var previousFocusedField: String?

    public init(viewModel: LeadCaptureViewModel = LeadCaptureViewModel()) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            DSResponsiveFormLayout { isRegularWidth in
                ScrollViewReader { proxy in
                    VStack(spacing: DSSpacing.xl) {
                        headerSection

                        if let entries = viewModel.submittedEntries {
                            SubmissionResultCard(entries: entries) {
                                viewModel.resetForm()
                            }
                            .transition(
                                .asymmetric(
                                    insertion: .scale(scale: 0.92)
                                        .combined(with: .opacity)
                                        .combined(with: .move(edge: .bottom)),
                                    removal: .scale(scale: 0.94)
                                        .combined(with: .opacity)
                                )
                            )
                        } else {
                            formCard(isRegularWidth: isRegularWidth)
                                .transition(
                                    .asymmetric(
                                        insertion: .scale(scale: 0.96)
                                            .combined(with: .opacity),
                                        removal: .scale(scale: 0.94)
                                            .combined(with: .opacity)
                                            .combined(with: .move(edge: .top))
                                    )
                                )
                        }
                    }
                    .animation(.spring(response: 0.48, dampingFraction: 0.82), value: viewModel.submittedPayload != nil)
                    .onChange(of: focusedField) { newFocus in
                        handleFocusChange(from: previousFocusedField, to: newFocus, proxy: proxy)
                        previousFocusedField = newFocus
                    }
                }
            }
            .background(DSColors.background.ignoresSafeArea())
            .navigationTitle("Lead Capture")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                    .font(DSTypography.button)
                    .foregroundColor(DSColors.accent)
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: DSSpacing.xs) {
            Text("Contact Information")
                .font(DSTypography.pageTitle)
                .foregroundColor(DSColors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("Please provide your details below. Fields marked with an asterisk (*) are mandatory.")
                .font(DSTypography.hint)
                .foregroundColor(DSColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func formCard(isRegularWidth: Bool) -> some View {
        VStack(spacing: DSSpacing.lg) {
            if isRegularWidth {
                regularWidthFormGrid
            } else {
                compactFormStack
            }

            submitButton
        }
        .padding(DSSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: DSRadius.lg)
                .fill(DSColors.surface)
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.lg)
                .stroke(DSColors.border, lineWidth: 1)
        )
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.visibleFields)
    }

    private var compactFormStack: some View {
        VStack(spacing: DSSpacing.md) {
            ForEach(viewModel.visibleFields) { field in
                DynamicFormFieldRenderer(
                    config: field,
                    viewModel: viewModel,
                    focusedFieldName: $focusedField
                )
                .id(field.name)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private var regularWidthFormGrid: some View {
        let rows = computeRegularRows(fields: viewModel.visibleFields)

        return VStack(spacing: DSSpacing.md) {
            ForEach(0..<rows.count, id: \.self) { index in
                let row = rows[index]
                if row.count == 2 {
                    HStack(alignment: .top, spacing: DSSpacing.md) {
                        DynamicFormFieldRenderer(
                            config: row[0],
                            viewModel: viewModel,
                            focusedFieldName: $focusedField
                        )
                        .id(row[0].name)
                        .frame(maxWidth: .infinity)

                        DynamicFormFieldRenderer(
                            config: row[1],
                            viewModel: viewModel,
                            focusedFieldName: $focusedField
                        )
                        .id(row[1].name)
                        .frame(maxWidth: .infinity)
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                } else if let field = row.first {
                    HStack(alignment: .top, spacing: DSSpacing.md) {
                        DynamicFormFieldRenderer(
                            config: field,
                            viewModel: viewModel,
                            focusedFieldName: $focusedField
                        )
                        .id(field.name)
                        .frame(maxWidth: field.columnSpan == .half ? .infinity : .infinity)

                        if field.columnSpan == .half {
                            Spacer()
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    // Pair consecutive .half fields; .full fields take a dedicated row
    private func computeRegularRows(fields: [FieldConfig]) -> [[FieldConfig]] {
        var rows: [[FieldConfig]] = []
        var currentRow: [FieldConfig] = []

        for field in fields {
            if field.columnSpan == .half {
                currentRow.append(field)
                if currentRow.count == 2 {
                    rows.append(currentRow)
                    currentRow = []
                }
            } else {
                if !currentRow.isEmpty {
                    rows.append(currentRow)
                    currentRow = []
                }
                rows.append([field])
            }
        }

        if !currentRow.isEmpty {
            rows.append(currentRow)
        }

        return rows
    }

    private var submitButton: some View {
        DSButton(
            "Submit Lead",
            systemImage: "paperplane.fill",
            style: .primary,
            isLoading: viewModel.isSubmitting
        ) {
            focusedField = nil
            viewModel.submit()
        }
        .padding(.top, DSSpacing.xs)
    }

    private func handleFocusChange(
        from oldFocus: String?,
        to newFocus: String?,
        proxy: ScrollViewProxy
    ) {
        if let blurred = oldFocus, blurred != newFocus {
            viewModel.onFieldBlur(blurred)
        }

        if let active = newFocus {
            #if canImport(UIKit)
            UISelectionFeedbackGenerator().selectionChanged()
            #endif
            withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                proxy.scrollTo(active, anchor: .center)
            }
        }
    }
}
