//
//  DynamicFormFieldRenderer.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI
import DesignSystem

public struct DynamicFormFieldRenderer: View {
    private let config: FieldConfig
    @ObservedObject private var viewModel: LeadCaptureViewModel
    private var focusedFieldName: FocusState<String?>.Binding

    public init(
        config: FieldConfig,
        viewModel: LeadCaptureViewModel,
        focusedFieldName: FocusState<String?>.Binding
    ) {
        self.config = config
        self.viewModel = viewModel
        self.focusedFieldName = focusedFieldName
    }

    public var body: some View {
        DSFormField(
            label: fieldLabel,
            isRequired: config.isRequired,
            isFocused: isFieldFocused,
            hint: config.hint,
            error: viewModel.errors[config.name]
        ) {
            controlView
        }
    }

    private var isFieldFocused: Bool {
        focusedFieldName.wrappedValue == config.name
    }

    private var fieldLabel: String? {
        // Checkboxes display agreement text directly in the control atom
        if case .checkbox = config.type {
            return nil
        }
        return config.label
    }

    @ViewBuilder
    private var controlView: some View {
        switch config.type {
        case .text(let placeholder):
            DSTextInput(
                text: textBinding,
                placeholder: placeholder,
                maxCharacters: config.maxCharacters,
                onlyDigits: config.onlyDigits,
                isFocused: isFieldFocused,
                hasError: hasError,
                keyboard: config.keyboard,
                autofill: config.autofill
            )
            .focused(focusedFieldName, equals: config.name)

        case .email(let placeholder):
            DSTextInput(
                text: textBinding,
                placeholder: placeholder,
                isFocused: isFieldFocused,
                hasError: hasError,
                keyboard: .emailAddress,
                autofill: .emailAddress,
                disableAutocorrection: true
            )
            .focused(focusedFieldName, equals: config.name)

        case .select(let options, let placeholder):
            DSSelect(
                selection: textBinding,
                options: options,
                placeholder: placeholder,
                isFocused: isFieldFocused,
                hasError: hasError
            ) { _ in
                viewModel.onFieldBlur(config.name)
            }
            .simultaneousGesture(TapGesture().onEnded {
                focusedFieldName.wrappedValue = config.name
            })

        case .textarea(let placeholder, let maxCharacters):
            DSTextArea(
                text: textBinding,
                placeholder: placeholder,
                maxCharacters: maxCharacters,
                isFocused: isFieldFocused,
                hasError: hasError
            )
            .focused(focusedFieldName, equals: config.name)

        case .checkbox(let agreementText):
            DSCheckbox(
                isChecked: boolBinding,
                label: agreementText,
                hasError: hasError
            ) { _ in
                viewModel.onFieldBlur(config.name)
            }
        }
    }

    private var textBinding: Binding<String> {
        Binding(
            get: { viewModel.stringValue(for: config.name) },
            set: { newValue in
                var filtered = newValue
                if config.onlyDigits {
                    filtered = filtered.filter { $0.isNumber }
                }
                if let max = config.maxCharacters {
                    filtered = String(filtered.prefix(max))
                }
                viewModel.updateValue(.text(filtered), for: config.name)
            }
        )
    }

    private var boolBinding: Binding<Bool> {
        Binding(
            get: { viewModel.boolValue(for: config.name) },
            set: { newValue in
                viewModel.updateValue(.bool(newValue), for: config.name)
            }
        )
    }

    private var hasError: Bool {
        viewModel.errors[config.name] != nil
    }
}
