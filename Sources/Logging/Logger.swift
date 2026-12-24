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

public struct Logger {
    @usableFromInline
    internal final class Storage: @unchecked Sendable {
        @usableFromInline
        var label: String

        @usableFromInline
        var handler: any LogHandler

        @usableFromInline
        init(label: String, handler: any LogHandler) {
            self.label = label
            self.handler = handler
        }

        @inlinable
        func copy() -> Storage {
            Storage(label: self.label, handler: self.handler)
        }
    }

    @usableFromInline
    internal var _storage: Storage
    public var label: String {
        self._storage.label
    }

    @inlinable
    public var handler: any LogHandler {
        _read {
            yield self._storage.handler
        }
        set {
            if !isKnownUniquelyReferenced(&self._storage) {
                self._storage = self._storage.copy()
            }
            self._storage.handler = newValue
        }
        _modify {
            if !isKnownUniquelyReferenced(&self._storage) {
                self._storage = self._storage.copy()
            }
            yield &self._storage.handler
        }
    }

    @inlinable
    public var metadataProvider: Logger.MetadataProvider? {
        self.handler.metadataProvider
    }

    @usableFromInline
    internal init(label: String, _ handler: any LogHandler) {
        self._storage = Storage(label: label, handler: handler)
    }
}

extension Logger {
    @inlinable
    public func log(
        level: Logger.Level,
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        #if MaxLogLevelDebug || MaxLogLevelInfo || MaxLogLevelNotice || MaxLogLevelWarning || MaxLogLevelError || MaxLogLevelCritical || MaxLogLevelNone
            switch level {
            case .trace:
                self.trace(
                    message(),
                    error: error(),
                    metadata: metadata(),
                    source: source(),
                    file: file,
                    function: function,
                    line: line
                )

            case .debug:
                self.debug(
                    message(),
                    error: error(),
                    metadata: metadata(),
                    source: source(),
                    file: file,
                    function: function,
                    line: line
                )

            case .info:
                self.info(
                    message(),
                    error: error(),
                    metadata: metadata(),
                    source: source(),
                    file: file,
                    function: function,
                    line: line
                )

            case .notice:
                self.notice(
                    message(),
                    error: error(),
                    metadata: metadata(),
                    source: source(),
                    file: file,
                    function: function,
                    line: line
                )

            case .warning:
                self.warning(
                    message(),
                    error: error(),
                    metadata: metadata(),
                    source: source(),
                    file: file,
                    function: function,
                    line: line
                )

            case .error:
                self.error(
                    message(),
                    error: error(),
                    metadata: metadata(),
                    source: source(),
                    file: file,
                    function: function,
                    line: line
                )

            case .critical:
                self.critical(
                    message(),
                    error: error(),
                    metadata: metadata(),
                    source: source(),
                    file: file,
                    function: function,
                    line: line
                )
            }
        #else
            self._log(
                level: level,
                message(),
                error: error(),
                metadata: metadata(),
                source: source(),
                file: file,
                function: function,
                line: line
            )
        #endif
    }

    @inlinable
    public func log(
        level: Logger.Level,
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.log(
            level: level,
            message(),
            error: nil,
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    package func _log(
        level: Logger.Level,
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        if self.logLevel <= level {
            self.handler.log(
                event: LogEvent(
                    level: level,
                    message: message(),
                    error: error(),
                    metadata: metadata(),
                    source: source(),
                    file: file,
                    function: function,
                    line: line
                )
            )
        }
    }

    @inlinable
    public func log(
        level: Logger.Level,
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.log(
            level: level,
            message(),
            error: nil,
            metadata: metadata(),
            source: nil,
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    public subscript(metadataKey metadataKey: String) -> Logger.Metadata.Value? {
        get {
            self.handler[metadataKey: metadataKey]
        }
        set {
            #if !MaxLogLevelNone
                self.handler[metadataKey: metadataKey] = newValue
            #endif
        }
    }

    @inlinable
    public var logLevel: Logger.Level {
        get {
            self.handler.logLevel
        }
        set {
            #if !MaxLogLevelNone
                self.handler.logLevel = newValue
            #endif
        }
    }
}

extension Logger {
    @inlinable
    public func trace(
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        #if !MaxLogLevelDebug && !MaxLogLevelInfo && !MaxLogLevelNotice && !MaxLogLevelWarning && !MaxLogLevelError && !MaxLogLevelCritical && !MaxLogLevelNone
            self._log(
                level: .trace,
                message(),
                error: error(),
                metadata: metadata(),
                source: source(),
                file: file,
                function: function,
                line: line
            )
        #endif
    }

    @inlinable
    public func trace(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.trace(
            message(),
            error: nil,
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    public func trace(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.trace(message(), metadata: metadata(), source: nil, file: file, function: function, line: line)
    }

    @inlinable
    public func debug(
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        #if !MaxLogLevelInfo && !MaxLogLevelNotice && !MaxLogLevelWarning && !MaxLogLevelError && !MaxLogLevelCritical && !MaxLogLevelNone
            self._log(
                level: .debug,
                message(),
                error: error(),
                metadata: metadata(),
                source: source(),
                file: file,
                function: function,
                line: line
            )
        #endif
    }

    @inlinable
    public func debug(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.debug(
            message(),
            error: nil,
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    public func debug(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.debug(message(), metadata: metadata(), source: nil, file: file, function: function, line: line)
    }

    @inlinable
    public func info(
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        #if !MaxLogLevelNotice && !MaxLogLevelWarning && !MaxLogLevelError && !MaxLogLevelCritical && !MaxLogLevelNone
            self._log(
                level: .info,
                message(),
                error: error(),
                metadata: metadata(),
                source: source(),
                file: file,
                function: function,
                line: line
            )
        #endif
    }

    @inlinable
    public func info(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.info(
            message(),
            error: nil,
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    public func info(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.info(message(), metadata: metadata(), source: nil, file: file, function: function, line: line)
    }

    @inlinable
    public func notice(
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        #if !MaxLogLevelWarning && !MaxLogLevelError && !MaxLogLevelCritical && !MaxLogLevelNone
            self._log(
                level: .notice,
                message(),
                error: error(),
                metadata: metadata(),
                source: source(),
                file: file,
                function: function,
                line: line
            )
        #endif
    }

    @inlinable
    public func notice(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.notice(
            message(),
            error: nil,
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    public func notice(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.notice(message(), metadata: metadata(), source: nil, file: file, function: function, line: line)
    }

    @inlinable
    public func warning(
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        #if !MaxLogLevelError && !MaxLogLevelCritical && !MaxLogLevelNone
            self._log(
                level: .warning,
                message(),
                error: error(),
                metadata: metadata(),
                source: source(),
                file: file,
                function: function,
                line: line
            )
        #endif
    }

    @inlinable
    public func warning(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.warning(
            message(),
            error: nil,
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    public func warning(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.warning(message(), metadata: metadata(), source: nil, file: file, function: function, line: line)
    }

    @inlinable
    public func error(
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        #if !MaxLogLevelCritical && !MaxLogLevelNone
            self._log(
                level: .error,
                message(),
                error: error(),
                metadata: metadata(),
                source: source(),
                file: file,
                function: function,
                line: line
            )
        #endif
    }

    @inlinable
    public func error(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.error(
            message(),
            error: nil,
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    public func error(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.error(message(), metadata: metadata(), source: nil, file: file, function: function, line: line)
    }

    @inlinable
    public func critical(
        _ message: @autoclosure () -> Logger.Message,
        error: @autoclosure () -> (any Swift.Error)? = nil,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        #if !MaxLogLevelNone
            self._log(
                level: .critical,
                message(),
                error: error(),
                metadata: metadata(),
                source: source(),
                file: file,
                function: function,
                line: line
            )
        #endif
    }

    @inlinable
    public func critical(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.critical(
            message(),
            error: nil,
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }

    @inlinable
    public func critical(
        _ message: @autoclosure () -> Logger.Message,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        self.critical(message(), metadata: metadata(), source: nil, file: file, function: function, line: line)
    }
}

extension Logger {
    public typealias Metadata = [String: MetadataValue]
}

extension Logger {

    public init(label: String) {
        self.init(label: label, LoggingSystem.factory(label, LoggingSystem.metadataProvider))
    }

    public init(label: String, factory: (String) -> any LogHandler) {
        self = Logger(label: label, factory(label))
    }

    public init(label: String, factory: (String, Logger.MetadataProvider?) -> any LogHandler) {
        self = Logger(label: label, factory(label, LoggingSystem.metadataProvider))
    }

    public init(label: String, metadataProvider: MetadataProvider) {
        self = Logger(
            label: label,
            factory: { label in
                var handler = LoggingSystem.factory(label, metadataProvider)
                handler.metadataProvider = metadataProvider
                return handler
            }
        )
    }
}

extension Logger {
    @inlinable
    internal static func currentModule(filePath: String = #file) -> String {
        let utf8All = filePath.utf8
        return filePath.utf8.lastIndex(of: UInt8(ascii: "/")).flatMap { lastSlash -> Substring? in
            utf8All[..<lastSlash].lastIndex(of: UInt8(ascii: "/")).map { secondLastSlash -> Substring in
                filePath[utf8All.index(after: secondLastSlash)..<lastSlash]
            }
        }.map {
            String($0)
        } ?? "n/a"
    }

    @inlinable
    internal static func currentModule(fileID: String = #fileID) -> String {
        let utf8All = fileID.utf8
        let searchStart: String.UTF8View.Index
        if utf8All.first == UInt8(ascii: "`") {
            guard let closingBacktickIndex = utf8All.dropFirst().firstIndex(of: UInt8(ascii: "`")) else {
                return "n/a"
            }
            searchStart = utf8All.index(after: closingBacktickIndex)
        } else {
            searchStart = utf8All.startIndex
        }
        guard let slashIndex = utf8All[searchStart...].firstIndex(of: UInt8(ascii: "/")) else { return "n/a" }
        return String(fileID[..<slashIndex])
    }
}

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension Logger {
    @usableFromInline
    static let taskLocalLogger: TaskLocal<Logger> = TaskLocal(wrappedValue: Logger(label: ""))

    @inlinable
    nonisolated(nonsending) static func withTaskLocalLogger<Return, Failure: Swift.Error>(
        _ value: Logger,
        operation: nonisolated(nonsending) () async throws(Failure) -> Return
    ) async throws(Failure) -> Return {
        let result: Result<Return, Failure> = await Self.taskLocalLogger.withValue(value) {
            do throws(Failure) {
                return .success(try await operation())
            } catch {
                return .failure(error)
            }
        }
        return try result.get()
    }

    @inlinable
    static func withTaskLocalLogger<Return, Failure: Swift.Error>(
        _ value: Logger,
        operation: () throws(Failure) -> Return
    ) throws(Failure) -> Return {
        let result: Result<Return, Failure> = Self.taskLocalLogger.withValue(value) {
            do throws(Failure) {
                return .success(try operation())
            } catch {
                return .failure(error)
            }
        }
        return try result.get()
    }

    @inlinable
    public static var current: Logger {
        Self.taskLocalLogger.get()
    }
}

extension Logger: Sendable {}
