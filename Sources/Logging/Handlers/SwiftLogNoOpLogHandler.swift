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

public struct SwiftLogNoOpLogHandler: LogHandler {
    public init() {}

    public init(_: String) {}
}

extension SwiftLogNoOpLogHandler {

    @inlinable public func log(event: LogEvent) {}

    @available(*, deprecated, renamed: "log(event:)")
    @inlinable public func log(
        level: Logger.Level,
        message: Logger.Message,
        metadata: Logger.Metadata?,
        source: String,
        file: String,
        function: String,
        line: UInt
    ) {}

    @available(*, deprecated, renamed: "log(event:)")
    @inlinable public func log(
        level: Logging.Logger.Level,
        message: Logging.Logger.Message,
        metadata: Logging.Logger.Metadata?,
        file: String,
        function: String,
        line: UInt
    ) {}

    @inlinable public subscript(metadataKey _: String) -> Logger.Metadata.Value? {
        get {
            nil
        }
        set {}
    }

    @inlinable public var metadata: Logger.Metadata {
        get {
            [:]
        }
        set {}
    }

    @inlinable public var logLevel: Logger.Level {
        get {
            .critical
        }
        set {}
    }
}
