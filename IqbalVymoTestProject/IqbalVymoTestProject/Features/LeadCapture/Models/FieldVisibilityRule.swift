//
//  FieldVisibilityRule.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import Foundation

public enum FieldVisibilityRule: Equatable {
    case always
    case matches(fieldName: String, equals: String)
}
