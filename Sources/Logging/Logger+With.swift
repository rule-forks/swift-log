// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Logging API open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift Logging API project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift Logging API project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

// MARK: - withLogger() free functions for task-local logger

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
@inlinable
public func withLogger<Result, Failure: Swift.Error>(
    _ logger: Logger,
    _ operation: (Logger) throws(Failure) -> Result
) throws(Failure) -> Result {
    return try Logger.withTaskLocalLogger(logger) { () throws(Failure) -> Result in
        try operation(logger)
    }
}

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
@inlinable
nonisolated(nonsending) public func withLogger<Result, Failure: Swift.Error>(
    _ logger: Logger,
    _ operation: nonisolated(nonsending) (Logger) async throws(Failure) -> Result
) async throws(Failure) -> Result {
    return try await Logger.withTaskLocalLogger(logger) { () async throws(Failure) -> Result in
        try await operation(logger)
    }
}

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
@inlinable
public func withLogger<Result, Failure: Swift.Error>(
    mergingMetadata metadata: @autoclosure () -> Logger.Metadata,
    _ operation: (Logger) throws(Failure) -> Result
) throws(Failure) -> Result {
    var logger = Logger.current
    for (key, value) in metadata() {
        logger[metadataKey: key] = value
    }
    return try Logger.withTaskLocalLogger(logger) { () throws(Failure) -> Result in
        try operation(logger)
    }
}

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
@inlinable
nonisolated(nonsending) public func withLogger<Result, Failure: Swift.Error>(
    mergingMetadata metadata: @autoclosure () -> Logger.Metadata,
    _ operation: nonisolated(nonsending) (Logger) async throws(Failure) -> Result
) async throws(Failure) -> Result {
    var logger = Logger.current
    for (key, value) in metadata() {
        logger[metadataKey: key] = value
    }
    return try await Logger.withTaskLocalLogger(logger) { () async throws(Failure) -> Result in
        try await operation(logger)
    }
}

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
@inlinable
public func withLogger<Result, Failure: Swift.Error>(
    logLevel: Logger.Level? = nil,
    handler: (any LogHandler)? = nil,
    metadata: @autoclosure () -> Logger.Metadata? = nil,
    _ operation: (Logger) throws(Failure) -> Result
) throws(Failure) -> Result {
    var logger = Logger.current
    if let handler {
        logger.handler = handler
    }
    if let logLevel {
        logger.logLevel = logLevel
    }
    if let metadata = metadata() {
        logger.handler.metadata = metadata
    }
    return try Logger.withTaskLocalLogger(logger) { () throws(Failure) -> Result in
        try operation(logger)
    }
}

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
@inlinable
nonisolated(nonsending) public func withLogger<Result, Failure: Swift.Error>(
    logLevel: Logger.Level? = nil,
    handler: (any LogHandler)? = nil,
    metadata: @autoclosure () -> Logger.Metadata? = nil,
    _ operation: nonisolated(nonsending) (Logger) async throws(Failure) -> Result
) async throws(Failure) -> Result {
    var logger = Logger.current
    if let handler {
        logger.handler = handler
    }
    if let logLevel {
        logger.logLevel = logLevel
    }
    if let metadata = metadata() {
        logger.handler.metadata = metadata
    }
    return try await Logger.withTaskLocalLogger(logger) { () async throws(Failure) -> Result in
        try await operation(logger)
    }
}
