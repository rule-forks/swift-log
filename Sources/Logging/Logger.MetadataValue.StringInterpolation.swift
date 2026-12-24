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

extension Logger.MetadataValue {
    public struct StringInterpolation: StringInterpolationProtocol, Sendable {
        @usableFromInline
        internal var output: String = ""

        @usableFromInline
        internal var attributes: Logger.MetadataValueAttributes = .init()

        @usableFromInline
        internal var hasAttributes: Bool = false

        @inlinable
        public init(literalCapacity: Int, interpolationCount: Int) {
            self.output.reserveCapacity(literalCapacity + interpolationCount * 2)
        }

        @inlinable
        public mutating func appendLiteral(_ literal: String) {
            self.output.append(literal)
        }

        @inlinable
        internal mutating func _mergeAttributes(_ attributes: Logger.MetadataValueAttributes) {
            if self.hasAttributes {
                self.attributes._merge(from: attributes)
            } else {
                self.attributes = attributes
            }
            self.hasAttributes = true
        }

        @inlinable
        public mutating func appendInterpolation<T: TextOutputStreamable & CustomStringConvertible>(
            _ value: T
        ) {
            value.write(to: &self.output)
        }

        @inlinable
        public mutating func appendInterpolation<T: TextOutputStreamable>(
            _ value: T
        ) {
            value.write(to: &self.output)
        }

        @inlinable
        public mutating func appendInterpolation<T: CustomStringConvertible>(
            _ value: T
        ) {
            self.output.append(value.description)
        }

        @inlinable
        public mutating func appendInterpolation<T>(
            _ value: T
        ) {
            self.output.append(String(describing: value))
        }

        @inlinable
        public mutating func appendInterpolation<T: TextOutputStreamable & CustomStringConvertible>(
            _ value: T?,
            default defaultValue: @autoclosure () -> some StringProtocol
        ) {
            if let value {
                self.appendInterpolation(value)
            } else {
                self.output.append(String(defaultValue()))
            }
        }

        @inlinable
        public mutating func appendInterpolation<T: TextOutputStreamable>(
            _ value: T?,
            default defaultValue: @autoclosure () -> some StringProtocol
        ) {
            if let value {
                self.appendInterpolation(value)
            } else {
                self.output.append(String(defaultValue()))
            }
        }

        @inlinable
        public mutating func appendInterpolation<T: CustomStringConvertible>(
            _ value: T?,
            default defaultValue: @autoclosure () -> some StringProtocol
        ) {
            if let value {
                self.appendInterpolation(value)
            } else {
                self.output.append(String(defaultValue()))
            }
        }

        @inlinable
        public mutating func appendInterpolation<T>(
            _ value: T?,
            default defaultValue: @autoclosure () -> some StringProtocol
        ) {
            if let value {
                self.appendInterpolation(value)
            } else {
                self.output.append(String(defaultValue()))
            }
        }

        @inlinable
        public mutating func appendInterpolation<T: TextOutputStreamable & CustomStringConvertible>(
            _ value: T,
            attributes: @Sendable (inout Logger.MetadataValueAttributes) -> Void
        ) {
            value.write(to: &self.output)
            attributes(&self.attributes)
            self.hasAttributes = true
        }

        @inlinable
        public mutating func appendInterpolation<T: TextOutputStreamable>(
            _ value: T,
            attributes: @Sendable (inout Logger.MetadataValueAttributes) -> Void
        ) {
            value.write(to: &self.output)
            attributes(&self.attributes)
            self.hasAttributes = true
        }

        @inlinable
        public mutating func appendInterpolation<T: CustomStringConvertible>(
            _ value: T,
            attributes: @Sendable (inout Logger.MetadataValueAttributes) -> Void
        ) {
            self.output.append(value.description)
            attributes(&self.attributes)
            self.hasAttributes = true
        }

        @inlinable
        public mutating func appendInterpolation<T>(
            _ value: T,
            attributes: @Sendable (inout Logger.MetadataValueAttributes) -> Void
        ) {
            self.output.append(String(describing: value))
            attributes(&self.attributes)
            self.hasAttributes = true
        }

        @inlinable
        public mutating func appendInterpolation<T: TextOutputStreamable & CustomStringConvertible>(
            _ value: T,
            attributes: Logger.MetadataValueAttributes
        ) {
            value.write(to: &self.output)
            self._mergeAttributes(attributes)
        }

        @inlinable
        public mutating func appendInterpolation<T: TextOutputStreamable>(
            _ value: T,
            attributes: Logger.MetadataValueAttributes
        ) {
            value.write(to: &self.output)
            self._mergeAttributes(attributes)
        }

        @inlinable
        public mutating func appendInterpolation<T: CustomStringConvertible>(
            _ value: T,
            attributes: Logger.MetadataValueAttributes
        ) {
            self.output.append(value.description)
            self._mergeAttributes(attributes)
        }

        @inlinable
        public mutating func appendInterpolation<T>(
            _ value: T,
            attributes: Logger.MetadataValueAttributes
        ) {
            self.output.append(String(describing: value))
            self._mergeAttributes(attributes)
        }
    }
}
