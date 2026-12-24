//
//  FormValidator.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import Foundation

public struct FormValidator {
    private static let emailPredicate = NSPredicate(
        format: "SELF MATCHES[c] %@",
        "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
    )

    public static func isVisible(field: FieldConfig, values: [String: FormValue]) -> Bool {
        switch field.visibility {
        case .always:
            return true
        case .matches(let targetField, let expectedValue):
            guard let actualValue = values[targetField] else { return false }
            return actualValue.textValue == expectedValue
        }
    }

    /// Evaluates all visible fields. Hidden fields are excluded from validation and submission blocking.
    public static func validateAll(
        configs: [FieldConfig],
        values: [String: FormValue]
    ) -> [String: String] {
        var errors: [String: String] = [:]

        for config in configs {
            guard isVisible(field: config, values: values) else { continue }

            if let error = validateField(config: config, value: values[config.name], values: values) {
                errors[config.name] = error
            }
        }

        return errors
    }

    public static func validateField(
        config: FieldConfig,
        value: FormValue?,
        values: [String: FormValue]
    ) -> String? {
        guard isVisible(field: config, values: values) else { return nil }

        for rule in config.validations {
            if let error = evaluate(rule: rule, value: value, type: config.type) {
                return error
            }
        }

        return nil
    }

    private static func evaluate(
        rule: ValidationRule,
        value: FormValue?,
        type: FieldType
    ) -> String? {
        switch rule {
        case .required(let message):
            guard let val = value, !val.isEmpty else {
                return message
            }
            return nil

        case .email(let message):
            guard let val = value else { return nil }
            let text = val.textValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return nil }
            return emailPredicate.evaluate(with: text) ? nil : message

        case .digitsOnly(let message):
            guard let val = value else { return nil }
            let text = val.textValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return nil }
            let nonDigits = CharacterSet.decimalDigits.inverted
            return text.rangeOfCharacter(from: nonDigits) == nil ? nil : message

        case .exactLength(let count, let message):
            guard let val = value else { return nil }
            let text = val.textValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return nil }
            return text.count == count ? nil : message

        case .maxLength(let count, let message):
            guard let val = value else { return nil }
            let text = val.textValue
            return text.count <= count ? nil : message
        }
    }
}
