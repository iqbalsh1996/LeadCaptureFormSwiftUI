//
//  LeadCaptureViewModel.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import SwiftUI
import Combine
import DesignSystem

#if canImport(UIKit)
import UIKit
#endif

public struct SubmittedFieldEntry: Identifiable, Equatable {
    public var id: String { label }
    public let label: String
    public let value: String

    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }
}

public final class LeadCaptureViewModel: ObservableObject {
    @Published public private(set) var fields: [FieldConfig]
    @Published public private(set) var values: [String: FormValue] = [:]
    @Published public private(set) var errors: [String: String] = [:]
    @Published public private(set) var touchedFields: Set<String> = []
    @Published public var submittedPayload: [String: String]? = nil
    @Published public var submittedEntries: [SubmittedFieldEntry]? = nil
    @Published public private(set) var isSubmitting: Bool = false

    public init(fields: [FieldConfig] = LeadFormConfig.fields) {
        self.fields = fields
    }

    public var visibleFields: [FieldConfig] {
        fields.filter { FormValidator.isVisible(field: $0, values: values) }
    }

    public func stringValue(for fieldName: String) -> String {
        values[fieldName]?.textValue ?? ""
    }

    public func boolValue(for fieldName: String) -> Bool {
        values[fieldName]?.boolValue ?? false
    }

    public func updateValue(_ value: FormValue, for fieldName: String) {
        var processedValue = value
        if let config = fields.first(where: { $0.name == fieldName }), case .text(let raw) = value {
            var text = raw
            if config.onlyDigits {
                text = text.filter { $0.isNumber }
            }
            if let max = config.maxCharacters {
                text = String(text.prefix(max))
            }
            processedValue = .text(text)
        }
        values[fieldName] = processedValue

        // Clear dependent company state when lead type is switched away from Company
        if fieldName == "leadType" && value.textValue != "Company" {
            values.removeValue(forKey: "companyName")
            errors.removeValue(forKey: "companyName")
            touchedFields.remove("companyName")
        }

        if touchedFields.contains(fieldName) {
            validateField(fieldName)
        }
    }

    public func onFieldBlur(_ fieldName: String) {
        touchedFields.insert(fieldName)
        validateField(fieldName)
    }

    private func validateField(_ fieldName: String) {
        guard let config = fields.first(where: { $0.name == fieldName }) else { return }

        let error = FormValidator.validateField(
            config: config,
            value: values[fieldName],
            values: values
        )

        withAnimation(.easeInOut(duration: 0.15)) {
            if let error = error {
                errors[fieldName] = error
            } else {
                errors.removeValue(forKey: fieldName)
            }
        }
    }

    public func submit() {
        for field in visibleFields {
            touchedFields.insert(field.name)
        }

        let allErrors = FormValidator.validateAll(configs: fields, values: values)

        withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
            self.errors = allErrors
        }

        guard allErrors.isEmpty else {
            #if canImport(UIKit)
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            #endif
            return
        }

        var payload: [String: String] = [:]
        var entries: [SubmittedFieldEntry] = []
        for field in visibleFields {
            let str = values[field.name]?.textValue ?? ""
            payload[field.label] = str
            if !str.isEmpty {
                entries.append(SubmittedFieldEntry(label: field.label, value: str))
            }
        }

        withAnimation(.easeInOut(duration: 0.15)) {
            self.isSubmitting = true
        }

        Task { @MainActor in
            // Natural processing delay for tactile button feedback and smooth keyboard dismissal
            try? await Task.sleep(nanoseconds: 350_000_000)

            #if canImport(UIKit)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            #endif

            withAnimation(.spring(response: 0.48, dampingFraction: 0.82)) {
                self.isSubmitting = false
                self.submittedPayload = payload
                self.submittedEntries = entries
            }
        }
    }

    public func resetForm() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            values.removeAll()
            errors.removeAll()
            touchedFields.removeAll()
            submittedPayload = nil
            submittedEntries = nil
        }
    }
}
