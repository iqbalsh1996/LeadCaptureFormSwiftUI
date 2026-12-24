//
//  LeadFormConfig.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import Foundation
import DesignSystem

public enum LeadFormConfig {
    public static let fields: [FieldConfig] = [
        FieldConfig(
            name: "fullName",
            type: .text(placeholder: "Jane Doe"),
            label: "Full Name",
            autofill: .name,
            validations: [
                .required(message: "Full name is required.")
            ],
            columnSpan: .half
        ),
        FieldConfig(
            name: "email",
            type: .email(placeholder: "jane@company.com"),
            label: "Email Address",
            keyboard: .emailAddress,
            autofill: .emailAddress,
            validations: [
                .required(message: "Email address is required."),
                .email(message: "Please enter a valid email address.")
            ],
            columnSpan: .half
        ),
        FieldConfig(
            name: "leadType",
            type: .select(
                options: ["Individual", "Company"],
                placeholder: "Select lead type"
            ),
            label: "Lead Type",
            validations: [
                .required(message: "Please select a lead type.")
            ],
            columnSpan: .half
        ),
        FieldConfig(
            name: "companyName",
            type: .text(placeholder: "Acme Corporation"),
            label: "Company Name",
            validations: [
                .required(message: "Company name is required.")
            ],
            visibility: .matches(fieldName: "leadType", equals: "Company"),
            columnSpan: .half
        ),
        FieldConfig(
            name: "phone",
            type: .text(placeholder: "5551234567"),
            label: "Phone",
            maxCharacters: 10,
            onlyDigits: true,
            keyboard: .phonePad,
            autofill: .telephoneNumber,
            validations: [
                .required(message: "Phone number is required."),
                .digitsOnly(message: "Phone must contain numbers only."),
                .exactLength(count: 10, message: "Phone number must be exactly 10 digits.")
            ],
            columnSpan: .full
        ),
        FieldConfig(
            name: "notes",
            type: .textarea(
                placeholder: "Add any additional context or project requirements...",
                maxCharacters: 200
            ),
            label: "Notes",
            hint: "Optional. Up to 200 characters.",
            validations: [
                .maxLength(count: 200, message: "Notes cannot exceed 200 characters.")
            ],
            columnSpan: .full
        ),
        FieldConfig(
            name: "consent",
            type: .checkbox(
                agreementText: "I agree to receive communications and accept the terms of service."
            ),
            label: "Consent",
            validations: [
                .required(message: "Consent is required to continue.")
            ],
            columnSpan: .full
        )
    ]
}
