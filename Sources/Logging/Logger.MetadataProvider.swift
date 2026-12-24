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

extension Logger {
    public struct MetadataProvider: _SwiftLogSendable {
        @usableFromInline
        internal let _provideMetadata: @Sendable () -> Metadata

        public init(_ provideMetadata: @escaping @Sendable () -> Metadata) {
            self._provideMetadata = provideMetadata
        }

        public func get() -> Metadata {
            self._provideMetadata()
        }
    }
}

extension Logger.MetadataProvider {
    public static func multiplex(_ providers: [Logger.MetadataProvider]) -> Logger.MetadataProvider? {
        assert(!providers.isEmpty, "providers MUST NOT be empty")

        return Logger.MetadataProvider {
            providers.reduce(into: Logger.Metadata()) { merged, provider in
                let provided = provider.get()
                guard !provided.isEmpty else { return }
                merged.merge(provided, uniquingKeysWith: { _, rhs in rhs })
            }
        }
    }
}
