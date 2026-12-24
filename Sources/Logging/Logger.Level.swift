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

    public enum Level: String, Codable, CaseIterable {
        case trace

        case debug

        case info

        case notice

        case warning

        case error

        case critical
    }
}

extension Logger.Level {
    internal var ruleLevel: Log.Level {
        switch self {
        case .trace: .trace
        case .debug: .debug
        case .info: .info
        case .notice: .notice
        case .warning: .warning
        case .error: .error
        case .critical: .critical
        }
    }
}

extension Logger.Level: Comparable {
    public static func < (lhs: Logger.Level, rhs: Logger.Level) -> Bool {
        lhs.ruleLevel < rhs.ruleLevel
    }
}

extension Logger.Level: CustomStringConvertible, LosslessStringConvertible {
    public var description: String {
        self.rawValue
    }

    public init?(_ description: String) {
        self.init(rawValue: description.lowercased())
    }
}
extension Logger.Level: Sendable {}
