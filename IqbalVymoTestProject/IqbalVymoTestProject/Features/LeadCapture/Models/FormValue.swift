//
//  FormValue.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import Foundation

public enum FormValue: Equatable {
    case text(String)
    case bool(Bool)

    public var textValue: String {
        switch self {
        case .text(let str):
            return str
        case .bool(let val):
            return val ? "true" : "false"
        }
    }

    public var boolValue: Bool {
        switch self {
        case .bool(let val):
            return val
        case .text(let str):
            return !str.isEmpty
        }
    }

    public var isEmpty: Bool {
        switch self {
        case .text(let str):
            return str.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .bool(let val):
            return !val
        }
    }
}
