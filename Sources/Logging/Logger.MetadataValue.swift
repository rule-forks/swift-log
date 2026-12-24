// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Logging API open source project
//
// Copyright (c) 2018-2019 Apple Inc. and the Swift Logging API project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift Logging API project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

internal import Log

extension Logger {

    public enum MetadataValue {
        case string(String)

        case stringConvertible(any CustomStringConvertible & Sendable)

        case dictionary(Metadata)

        case array([Metadata.Value])
    }
}

extension Logger.MetadataValue: Equatable {
    public static func == (lhs: Logger.Metadata.Value, rhs: Logger.Metadata.Value) -> Bool {
        switch (lhs, rhs) {
        case (.string(let lhs), .string(let rhs)):
            return lhs == rhs

        case (.stringConvertible(let lhs), .stringConvertible(let rhs)):
            return lhs.description == rhs.description

        case (.array(let lhs), .array(let rhs)):
            return lhs == rhs

        case (.dictionary(let lhs), .dictionary(let rhs)):
            return lhs == rhs

        default:
            return false
        }
    }
}

extension Logger.MetadataValue: ExpressibleByStringLiteral {
    public typealias StringLiteralType = String

    public init(stringLiteral value: String) {
        self = .string(value)
    }
}

extension Logger.MetadataValue: CustomStringConvertible {
    public var description: String {
        switch self {
        case .string(let str):
            return str

        case .stringConvertible(let repr):
            return repr.description

        case .array(let list):
            let items = list.map { $0.quotedAsCollectionElement }
            return "[\(items.joined(separator: ", "))]"

        case .dictionary(let dict):
            guard !dict.isEmpty else { return "[:]" }
            let entries = dict.map { key, value in "\(key.debugDescription): \(value.quotedAsCollectionElement)" }
            return "[\(entries.joined(separator: ", "))]"
        }
    }

    private var quotedAsCollectionElement: String {
        switch self {
        case .string(let str):
            return str.debugDescription

        case .stringConvertible(let repr):
            return repr.description.debugDescription

        case .array, .dictionary:
            return self.description
        }
    }
}

extension Logger.MetadataValue: ExpressibleByDictionaryLiteral {
    public typealias Key = String
    public typealias Value = Logger.Metadata.Value

    public init(dictionaryLiteral elements: (String, Logger.Metadata.Value)...) {
        self = .dictionary(.init(uniqueKeysWithValues: elements))
    }
}

extension Logger.MetadataValue: ExpressibleByArrayLiteral {
    public typealias ArrayLiteralElement = Logger.Metadata.Value

    public init(arrayLiteral elements: Logger.Metadata.Value...) {
        self = .array(elements)
    }
}

extension Logger.MetadataValue: Sendable {}
