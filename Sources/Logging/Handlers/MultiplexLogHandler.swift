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

public struct MultiplexLogHandler: LogHandler {
    private var handlers: [any LogHandler]
    private var effectiveLogLevel: Logger.Level
    private var _metadataProvider: Logger.MetadataProvider?

    public init(_ handlers: [any LogHandler]) {
        assert(!handlers.isEmpty, "MultiplexLogHandler.handlers MUST NOT be empty")
        self.handlers = handlers
        self.effectiveLogLevel = handlers.map { $0.logLevel }.min() ?? .trace
    }

    public init(_ handlers: [any LogHandler], metadataProvider: Logger.MetadataProvider?) {
        assert(!handlers.isEmpty, "MultiplexLogHandler.handlers MUST NOT be empty")
        self.handlers = handlers
        self.effectiveLogLevel = handlers.map { $0.logLevel }.min() ?? .trace
        self._metadataProvider = metadataProvider
    }
}

extension MultiplexLogHandler {

    public var logLevel: Logger.Level {
        get {
            self.effectiveLogLevel
        }
        set {
            self.mutatingForEachHandler { $0.logLevel = newValue }
            self.effectiveLogLevel = newValue
        }
    }

    public var metadataProvider: Logger.MetadataProvider? {
        get {
            var providers = self.handlers.compactMap(\.metadataProvider)
            if let provider = self._metadataProvider {
                providers.append(provider)
            }
            return providers.count > 1 ? .multiplex(providers) : providers.first
        }
        set {
            self._metadataProvider = newValue
            self.mutatingForEachHandler { $0.metadataProvider = newValue }
        }
    }

    public func log(event: LogEvent) {
        var event = event
        if let provider = self._metadataProvider {
            var metadata = provider.get()
            if let explicit = event.metadata {
                metadata.merge(explicit, uniquingKeysWith: { _, explicit in explicit })
            }
            if !metadata.isEmpty {
                event.metadata = metadata
            }
        }
        for handler in self.handlers where handler.logLevel <= event.level {
            handler.log(event: event)
        }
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

    public var metadata: Logger.Metadata {
        get {
            var effective: Logger.Metadata = [:]

            effective.reserveCapacity(self.handlers.first?.metadata.count ?? 0)

            for handler in self.handlers {
                effective.merge(handler.metadata, uniquingKeysWith: { current, _ in current })
            }

            return effective
        }
        set {
            self.mutatingForEachHandler { $0.metadata = newValue }
        }
    }

    public subscript(metadataKey metadataKey: Logger.Metadata.Key) -> Logger.Metadata.Value? {
        get {
            for handler in self.handlers {
                if let value = handler[metadataKey: metadataKey] {
                    return value
                }
            }
            return nil
        }
        set {
            self.mutatingForEachHandler { $0[metadataKey: metadataKey] = newValue }
        }
    }

    private mutating func mutatingForEachHandler(_ mutator: (inout any LogHandler) -> Void) {
        for index in self.handlers.indices {
            mutator(&self.handlers[index])
        }
    }
}
