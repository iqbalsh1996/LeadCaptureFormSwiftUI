//
//  FieldType.swift
//  IqbalVymoTestProject
//
//  Created by Iqbal Sheikh on 23/11/26.
//

import Foundation

public enum FieldType: Equatable {
    case text(placeholder: String = "")
    case email(placeholder: String = "name@example.com")
    case select(options: [String], placeholder: String = "Select an option")
    case textarea(placeholder: String = "", maxCharacters: Int? = 200)
    case checkbox(agreementText: String)
}
