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

extension Logger {
    @usableFromInline
    internal struct AttributedStringCarrier: CustomStringConvertible, Sendable {
        @usableFromInline
        internal let string: String

        @usableFromInline
        internal let metadataAttributes: Logger.MetadataValueAttributes

        @usableFromInline
        internal init(string: String, metadataAttributes: Logger.MetadataValueAttributes) {
            self.string = string
            self.metadataAttributes = metadataAttributes
        }

        @inlinable
        internal var description: String { self.string }
    }
}
