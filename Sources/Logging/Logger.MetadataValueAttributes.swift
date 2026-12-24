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

// MARK: - MetadataValueAttributes storage

extension Logger {
    public struct MetadataValueAttributes: Sendable {
        public protocol Attribute: Sendable, RawRepresentable where RawValue == Int64 {}

        @usableFromInline
        internal struct Entry: Sendable, Equatable {
            @usableFromInline
            internal var key: ObjectIdentifier

            @usableFromInline
            internal var value: Int64

            @inlinable
            internal init(key: ObjectIdentifier, value: Int64) {
                self.key = key
                self.value = value
            }

            @inlinable
            internal init<Attr: Attribute>(_ attribute: Attr) {
                self.init(key: ObjectIdentifier(Attr.self), value: attribute.rawValue)
            }
        }

        @usableFromInline
        internal var _inline: Entry?

        @usableFromInline
        internal var _overflow: [Entry]?

        @inlinable
        public init() {}

        @inlinable
        public subscript<Attr: Attribute>(attribute: Attr.Type) -> Attr? {
            get {
                let id = ObjectIdentifier(Attr.self)
                if let inline = self._inline, inline.key == id { return Attr(rawValue: inline.value) }
                if let overflow = self._overflow {
                    for entry in overflow {
                        if entry.key == id { return Attr(rawValue: entry.value) }
                    }
                }
                return nil
            }
            set {
                if let newValue {
                    self._upsert(Entry(newValue))
                } else {
                    self._remove(key: ObjectIdentifier(Attr.self))
                }
            }
        }

        @inlinable
        internal mutating func _upsert(_ entry: Entry) {
            if let inline = self._inline, inline.key == entry.key {
                self._inline = entry
                return
            }
            if let idx = self._overflow?.firstIndex(where: { $0.key == entry.key }) {
                self._overflow?[idx] = entry
                return
            }
            if self._inline == nil {
                self._inline = entry
            } else {
                if self._overflow == nil {
                    self._overflow = [entry]
                } else {
                    self._overflow?.append(entry)
                }
            }
        }

        @inlinable
        internal mutating func _remove(key id: ObjectIdentifier) {
            if let inline = self._inline, inline.key == id {
                if var overflow = self._overflow, !overflow.isEmpty {
                    self._inline = overflow.removeLast()
                    self._overflow = overflow.isEmpty ? nil : overflow
                } else {
                    self._inline = nil
                }
                return
            }
            if let idx = self._overflow?.firstIndex(where: { $0.key == id }) {
                self._overflow?.remove(at: idx)
                if self._overflow?.isEmpty == true {
                    self._overflow = nil
                }
            }
        }

        @inlinable
        internal mutating func _merge(from other: Self) {
            if let inline = other._inline {
                self._upsert(inline)
            }
            if let overflow = other._overflow {
                for entry in overflow {
                    self._upsert(entry)
                }
            }
        }

        @inlinable
        internal func _isEqual(to other: Self) -> Bool {
            let lhsOverflowCount = self._overflow?.count ?? 0
            let rhsOverflowCount = other._overflow?.count ?? 0
            let lhsCount = (self._inline != nil ? 1 : 0) + lhsOverflowCount
            let rhsCount = (other._inline != nil ? 1 : 0) + rhsOverflowCount
            guard lhsCount == rhsCount else { return false }
            guard lhsCount > 0 else { return true }

            if let inline = self._inline {
                if !other._contains(inline) { return false }
            }
            if let overflow = self._overflow {
                for entry in overflow {
                    if !other._contains(entry) { return false }
                }
            }
            return true
        }

        @inlinable
        internal func _contains(_ entry: Entry) -> Bool {
            if self._inline == entry { return true }
            if let overflow = self._overflow {
                for e in overflow {
                    if e == entry { return true }
                }
            }
            return false
        }
    }
}

extension Logger.MetadataValueAttributes: Equatable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs._isEqual(to: rhs)
    }
}

extension Logger.MetadataValueAttributes: ExpressibleByArrayLiteral {
    @inlinable
    public init(arrayLiteral elements: any Logger.MetadataValueAttributes.Attribute...) {
        self.init()
        for element in elements {
            self._upsert(Entry(key: ObjectIdentifier(type(of: element)), value: element.rawValue))
        }
    }
}

extension Logger.MetadataValue {
    @inlinable
    public var attributes: Logger.MetadataValueAttributes {
        get {
            if case .stringConvertible(let box) = self,
                let carrier = box as? Logger.AttributedStringCarrier
            {
                return carrier.metadataAttributes
            }
            return .init()
        }
        set {
            switch self {
            case .string(let s):
                self = .stringConvertible(
                    Logger.AttributedStringCarrier(string: s, metadataAttributes: newValue)
                )

            case .stringConvertible(let box):
                self = .stringConvertible(
                    Logger.AttributedStringCarrier(string: box.description, metadataAttributes: newValue)
                )

            case .dictionary, .array:
                assertionFailure("Cannot set attributes on .dictionary or .array metadata values")
                return
            }
        }
    }

    @inlinable
    public static func attributed(
        _ value: some CustomStringConvertible & Sendable,
        attributes: Logger.MetadataValueAttributes
    ) -> Self {
        .stringConvertible(
            Logger.AttributedStringCarrier(
                string: String(describing: value),
                metadataAttributes: attributes
            )
        )
    }
}

extension Logger.MetadataValue: ExpressibleByStringInterpolation {

    @inlinable
    public init(stringInterpolation: StringInterpolation) {
        if stringInterpolation.hasAttributes {
            self = .stringConvertible(
                Logger.AttributedStringCarrier(
                    string: stringInterpolation.output,
                    metadataAttributes: stringInterpolation.attributes
                )
            )
        } else {
            self = .string(stringInterpolation.output)
        }
    }
}
