//
//  ValidationRule.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import Foundation

public enum ValidationRule: Equatable {
    case required(message: String = "This field is required.")
    case email(message: String = "Please enter a valid email address.")
    case exactLength(count: Int, message: String)
    case digitsOnly(message: String = "Only digits are allowed.")
    case maxLength(count: Int, message: String)
}
