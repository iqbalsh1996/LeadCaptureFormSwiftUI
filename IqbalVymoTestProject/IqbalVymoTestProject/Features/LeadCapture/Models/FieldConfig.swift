//
//  FieldConfig.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import Foundation
import DesignSystem

public struct FieldConfig: Identifiable, Equatable {
    public var id: String { name }

    public let name: String
    public let type: FieldType
    public let label: String
    public let hint: String?
    public let maxCharacters: Int?
    public let onlyDigits: Bool
    public let keyboard: DSKeyboardType
    public let autofill: DSAutofillType
    public let validations: [ValidationRule]
    public let visibility: FieldVisibilityRule
    public let columnSpan: DSColumnSpan

    public init(
        name: String,
        type: FieldType,
        label: String,
        hint: String? = nil,
        maxCharacters: Int? = nil,
        onlyDigits: Bool = false,
        keyboard: DSKeyboardType = .default,
        autofill: DSAutofillType = .none,
        validations: [ValidationRule] = [],
        visibility: FieldVisibilityRule = .always,
        columnSpan: DSColumnSpan = .full
    ) {
        self.name = name
        self.type = type
        self.label = label
        self.hint = hint
        self.maxCharacters = maxCharacters
        self.onlyDigits = onlyDigits
        self.keyboard = keyboard
        self.autofill = autofill
        self.validations = validations
        self.visibility = visibility
        self.columnSpan = columnSpan
    }

    public var isRequired: Bool {
        validations.contains { rule in
            if case .required = rule { return true }
            return false
        }
    }
}
