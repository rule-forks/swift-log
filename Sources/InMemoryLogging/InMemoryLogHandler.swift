// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Logging API open source project
//
// Copyright (c) 2018-2022 Apple Inc. and the Swift Logging API project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift Logging API project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

internal import Lock
internal import Log
public import Logging

public struct InMemoryLogHandler: LogHandler {
    public var metadata: Logger.Metadata = [:]
    public var metadataProvider: Logger.MetadataProvider?
    public var logLevel: Logger.Level = .info
    private let logStore: LogStore

    public struct Entry: Sendable, Equatable {
        public var level: Logger.Level
        public var message: Logger.Message
        public var error: (any Swift.Error)?
        public var metadata: Logger.Metadata

        public init(level: Logger.Level, message: Logger.Message, metadata: Logger.Metadata) {
            self.level = level
            self.message = message
            self.metadata = metadata
        }

        public init(
            level: Logger.Level,
            message: Logger.Message,
            error: (any Swift.Error)?,
            metadata: Logger.Metadata
        ) {
            self.level = level
            self.message = message
            self.error = error
            self.metadata = metadata
        }

        public static func == (lhs: Entry, rhs: Entry) -> Bool {
            lhs.level == rhs.level
                && lhs.message == rhs.message
                && lhs.metadata == rhs.metadata
                && errorsEqual(lhs.error, rhs.error)
        }

        private static func errorsEqual(_ lhs: (any Swift.Error)?, _ rhs: (any Swift.Error)?) -> Bool {
            lhs.map(Log.Failure.init) == rhs.map(Log.Failure.init)
        }
    }

    private final class LogStore: Sendable {
        private let _entries = Lock<[Entry]>([])

        fileprivate func append(
            level: Logger.Level,
            message: Logger.Message,
            error: (any Swift.Error)?,
            metadata: Logger.Metadata
        ) {
            self._entries.withLock {
                $0.append(
                    Entry(
                        level: level,
                        message: message,
                        error: error,
                        metadata: metadata
                    )
                )
            }
        }

        fileprivate func clear() {
            self._entries.withLock {
                $0.removeAll()
            }
        }

        var entries: [Entry] {
            self._entries.withLock { $0 }
        }
    }

    private init(logStore: LogStore) {
        self.logStore = logStore
    }

    public init() {
        self.init(logStore: .init())
    }

    public func log(event: LogEvent) {
        var merged = self.metadata

        if let provider = self.metadataProvider {
            let provided = provider.get()
            merged.merge(provided, uniquingKeysWith: { _, rhs in rhs })
        }

        if let eventMetadata = event.metadata {
            merged.merge(eventMetadata, uniquingKeysWith: { _, rhs in rhs })
        }

        self.logStore.append(
            level: event.level,
            message: event.message,
            error: event.error,
            metadata: merged
        )
    }

    @available(*, deprecated, renamed: "log(event:)")
    public func log(
        level: Logger.Level,
        message: Logger.Message,
        metadata: Logger.Metadata?,
        source: String,
        file: String,
        function: String,
        line: UInt
    ) {
        self.log(
            event: LogEvent(
                level: level,
                message: message,
                metadata: metadata,
                source: source,
                file: file,
                function: function,
                line: line
            )
        )
    }

    public subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get {
            self.metadata[key]
        }
        set {
            self.metadata[key] = newValue
        }
    }

    public var entries: [Entry] {
        self.logStore.entries
    }

    public func clear() {
        self.logStore.clear()
    }
}
