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

internal import Lock

public enum LoggingSystem: Sendable {

    #if DEBUG
        private static let _warnOnceBox: WarnOnceBox = WarnOnceBox()
    #endif

    #if DEBUG
        internal static func warnOnceLogHandlerNotSupportedMetadataProvider<Handler: LogHandler>(
            _ type: Handler.Type
        ) -> Bool {
            self._warnOnceBox.warnOnceLogHandlerNotSupportedMetadataProvider(type: type)
        }
    #endif
}

#if DEBUG
    private final class WarnOnceBox: Sendable {
        private let warnOnceLogHandlerNotSupportedMetadataProviderPerType = Lock::Lock<Set<ObjectIdentifier>>([])
    }

    extension WarnOnceBox {

        func warnOnceLogHandlerNotSupportedMetadataProvider<Handler: LogHandler>(type: Handler.Type) -> Bool {
            self.warnOnceLogHandlerNotSupportedMetadataProviderPerType.withLock { types in
                let id = ObjectIdentifier(type)
                let (inserted, _) = types.insert(id)
                return inserted
            }
        }
    }
#endif

extension LoggingSystem {
    private static let _factory = FactoryBox(
        { label, _ in StreamLogHandler.standardError(label: label) },
        violationErrorMesage: "logging system can only be initialized once per process."
    )
    private static let _metadataProviderFactory = MetadataProviderBox(
        nil,
        violationErrorMesage: "logging system can only be initialized once per process."
    )

    @preconcurrency
    public static func bootstrap(_ factory: @escaping @Sendable (String) -> any LogHandler) {
        self._factory.replace(
            { label, _ in
                factory(label)
            },
            validate: true
        )
    }

    @preconcurrency
    public static func bootstrap(
        _ factory: @escaping @Sendable (String, Logger.MetadataProvider?) -> any LogHandler,
        metadataProvider: Logger.MetadataProvider?
    ) {
        self._metadataProviderFactory.replace(metadataProvider, validate: true)
        self._factory.replace(factory, validate: true)
    }

    internal static func bootstrapInternal(_ factory: @escaping @Sendable (String) -> any LogHandler) {
        self._metadataProviderFactory.replace(nil, validate: false)
        self._factory.replace(
            { label, _ in
                factory(label)
            },
            validate: false
        )
    }

    internal static func bootstrapInternal(
        _ factory: @escaping @Sendable (String, Logger.MetadataProvider?) -> any LogHandler,
        metadataProvider: Logger.MetadataProvider?
    ) {
        self._metadataProviderFactory.replace(metadataProvider, validate: false)
        self._factory.replace(factory, validate: false)
    }

    internal static var factory: (String, Logger.MetadataProvider?) -> any LogHandler {
        { label, metadataProvider in
            self._factory.underlying(label, metadataProvider)
        }
    }

    internal static var isBootstrapped: Bool {
        self._factory.isInitialized
    }

    public static var metadataProvider: Logger.MetadataProvider? {
        self._metadataProviderFactory.underlying
    }

    private struct ReplaceOnceBox<BoxedType: Sendable>: ~Copyable, Sendable {
        private struct ReplaceOnce: Sendable {
            private(set) var initialized = false
            private var _underlying: BoxedType
            private let violationErrorMessage: String

            mutating func replaceUnderlying(_ underlying: BoxedType, validate: Bool) {
                precondition(!validate || !self.initialized, self.violationErrorMessage)
                self._underlying = underlying
                self.initialized = true
            }

            var underlying: BoxedType {
                self._underlying
            }

            init(underlying: BoxedType, violationErrorMessage: String) {
                self._underlying = underlying
                self.violationErrorMessage = violationErrorMessage
            }
        }

        private let storage: Lock::Lock<ReplaceOnce>

        init(_ underlying: BoxedType, violationErrorMesage: String) {
            self.storage = Lock::Lock(
                ReplaceOnce(underlying: underlying, violationErrorMessage: violationErrorMesage)
            )
        }

        func replace(_ newUnderlying: BoxedType, validate: Bool) {
            self.storage.withLock { $0.replaceUnderlying(newUnderlying, validate: validate) }
        }

        var underlying: BoxedType {
            self.storage.withLock { $0.underlying }
        }

        var isInitialized: Bool {
            self.storage.withLock { $0.initialized }
        }
    }

    private typealias FactoryBox = ReplaceOnceBox<
        @Sendable (_ label: String, _ provider: Logger.MetadataProvider?) -> any LogHandler
    >

    private typealias MetadataProviderBox = ReplaceOnceBox<Logger.MetadataProvider?>
}
