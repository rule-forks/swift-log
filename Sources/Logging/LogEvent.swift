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

public struct LogEvent: Sendable {
    public var level: Logger.Level

    public var message: Logger.Message

    public var error: (any Swift.Error)?

    public var metadata: Logger.Metadata?

    @usableFromInline
    internal var _source: String?

    // swift-linter:disable:next raw concept
    // REASON: the upstream's public property, a `#file` text that handlers print; a fork keeps its type.
    public var file: String

    public var function: String

    public var line: UInt

    public init(
        level: Logger.Level,
        message: Logger.Message,
        metadata: Logger.Metadata?,
        source: String?,
        file: String,
        function: String,
        line: UInt
    ) {
        self.init(
            level: level,
            message: message,
            error: nil,
            metadata: metadata,
            source: source,
            file: file,
            function: function,
            line: line
        )
    }

    public init(
        level: Logger.Level,
        message: Logger.Message,
        error: (any Swift.Error)?,
        metadata: Logger.Metadata?,
        source: String?,
        file: String,
        function: String,
        line: UInt
    ) {
        self.level = level
        self.message = message
        self.error = error
        self.metadata = metadata
        self._source = source
        self.file = file
        self.function = function
        self.line = line
    }
}

extension LogEvent {

    public var source: String {
        @inlinable get { self._source ?? Logger.currentModule(fileID: self.file) }
        @inlinable set { self._source = newValue }
    }
}
