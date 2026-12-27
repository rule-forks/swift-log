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

#if canImport(Darwin)
    import Darwin
#elseif os(Windows)
    import CRT
#elseif canImport(Glibc)
    @unsafe @preconcurrency import Glibc
#elseif canImport(Android)
    @unsafe @preconcurrency import Android
#elseif canImport(Musl)
    import Musl
#elseif canImport(WASILibc)
    import WASILibc
#else
    #error("Unsupported runtime")
#endif

public struct StreamLogHandler: LogHandler {

    private let stream: any TextOutputStream & Sendable
    private let label: String

    public var logLevel: Logger.Level = .info

    public var metadataProvider: Logger.MetadataProvider?

    public var timestampPrecision: TimestampPrecision = .seconds

    public var escapeWhitespace: Bool = true {
        didSet {
            self.prettyMetadata = self.prettify(self.metadata)
        }
    }

    private var prettyMetadata: String?
    public var metadata = Logger.Metadata() {
        didSet {
            self.prettyMetadata = self.prettify(self.metadata)
        }
    }

    public init(label: String, stream: any TextOutputStream & Sendable) {
        self.init(label: label, stream: stream, metadataProvider: LoggingSystem.metadataProvider)
    }

    public init(label: String, stream: any TextOutputStream & Sendable, metadataProvider: Logger.MetadataProvider?) {
        self.label = label
        self.stream = stream
        self.metadataProvider = metadataProvider
    }
}

extension StreamLogHandler {
    public static func standardOutput(label: String) -> StreamLogHandler {
        StreamLogHandler(
            label: label,
            stream: StdioOutputStream.stdout,
            metadataProvider: LoggingSystem.metadataProvider
        )
    }

    public static func standardOutput(label: String, metadataProvider: Logger.MetadataProvider?) -> StreamLogHandler {
        StreamLogHandler(label: label, stream: StdioOutputStream.stdout, metadataProvider: metadataProvider)
    }

    public static func standardError(label: String) -> StreamLogHandler {
        StreamLogHandler(
            label: label,
            stream: StdioOutputStream.stderr,
            metadataProvider: LoggingSystem.metadataProvider
        )
    }

    public static func standardError(label: String, metadataProvider: Logger.MetadataProvider?) -> StreamLogHandler {
        StreamLogHandler(label: label, stream: StdioOutputStream.stderr, metadataProvider: metadataProvider)
    }

    public subscript(metadataKey metadataKey: String) -> Logger.Metadata.Value? {
        get {
            self.metadata[metadataKey]
        }
        set {
            self.metadata[metadataKey] = newValue
        }
    }

    public func log(event: LogEvent) {
        let effectiveMetadata = StreamLogHandler.prepareMetadata(
            base: self.metadata,
            provider: self.metadataProvider,
            explicit: event.metadata,
            error: event.error,
        )

        let prettyMetadata: String?
        if let effectiveMetadata {
            prettyMetadata = self.prettify(effectiveMetadata)
        } else {
            prettyMetadata = self.prettyMetadata
        }

        let escapeWhitespace = self.escapeWhitespace
        let sanitizedLabel = StreamLogHandler.sanitize(self.label, escapeWhitespace: escapeWhitespace)
        let sanitizedSource = StreamLogHandler.sanitize(event.source, escapeWhitespace: escapeWhitespace)
        let sanitizedMessage = StreamLogHandler.sanitize(
            event.message.description,
            escapeWhitespace: escapeWhitespace
        )

        var stream = self.stream
        stream.write(
            "\(self.timestamp(precision: self.timestampPrecision)) \(event.level)\(sanitizedLabel.isEmpty ? "" : " ")\(sanitizedLabel):\(prettyMetadata.map { " \($0)" } ?? "") [\(sanitizedSource)] \(sanitizedMessage)\n"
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

    internal static func prepareMetadata(
        base: Logger.Metadata,
        provider: Logger.MetadataProvider?,
        explicit: Logger.Metadata?,
        error: (any Swift.Error)?,
    ) -> Logger.Metadata? {
        var metadata = base

        let provided = provider?.get() ?? [:]

        guard !provided.isEmpty || !((explicit ?? [:]).isEmpty) || error != nil else {
            return nil
        }

        if !provided.isEmpty {
            metadata.merge(provided, uniquingKeysWith: { _, provided in provided })
        }

        if let explicit, !explicit.isEmpty {
            metadata.merge(explicit, uniquingKeysWith: { _, explicit in explicit })
        }

        if let error {
            metadata["error.message"] = "\(error)"
            metadata["error.type"] = "\(String(reflecting: type(of: error)))"
        }

        return metadata
    }

    private func prettify(_ metadata: Logger.Metadata) -> String? {
        guard !metadata.isEmpty else { return nil }
        let escapeWhitespace = self.escapeWhitespace
        return metadata.lazy.sorted(by: { $0.key < $1.key })
            .map {
                let key = StreamLogHandler.sanitize($0, escapeWhitespace: escapeWhitespace)
                let value = StreamLogHandler.sanitizedDescription(of: $1, escapeWhitespace: escapeWhitespace)
                return "\(key)=\(value)"
            }
            .joined(separator: " ")
    }

    private static func sanitizedDescription(of value: Logger.MetadataValue, escapeWhitespace: Bool) -> String {
        switch value {
        case .array, .dictionary:
            return value.description

        case .string, .stringConvertible:
            return Self.sanitize(value.description, escapeWhitespace: escapeWhitespace)
        }
    }

    private static func sanitize(_ string: String, escapeWhitespace: Bool) -> String {
        guard string.utf8.contains(where: { $0 < 0x20 || $0 == 0x7F }) else { return string }
        var bytes: [UInt8] = []
        bytes.reserveCapacity(string.utf8.count)
        for byte in string.utf8 {
            switch byte {
            case UInt8(ascii: "\n") where escapeWhitespace:
                bytes += "\\n".utf8

            case UInt8(ascii: "\r") where escapeWhitespace:
                bytes += "\\r".utf8

            case UInt8(ascii: "\t") where escapeWhitespace:
                bytes += "\\t".utf8

            case UInt8(ascii: "\n"), UInt8(ascii: "\r"), UInt8(ascii: "\t"):
                bytes.append(byte)

            case 0x00...0x1F, 0x7F:
                bytes += (byte < 0x10 ? "\\x0" : "\\x").utf8
                bytes += String(byte, radix: 16, uppercase: true).utf8

            default:
                bytes.append(byte)
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    private func timestamp(precision: TimestampPrecision) -> String {
        var buffer = [CChar](repeating: 0, count: 255)
        var tzBuffer = [CChar](repeating: 0, count: 16)
        let milliseconds: Int
        #if os(Windows)
            var timeBuffer = __timeb64()
            _ = unsafe _ftime64_s(&timeBuffer)
            var localTime = tm()
            _ = unsafe _localtime64_s(&localTime, &timeBuffer.time)
            let written = unsafe strftime(&buffer, buffer.count, "%Y-%m-%dT%H:%M:%S", &localTime)
            let tzWritten = unsafe strftime(&tzBuffer, tzBuffer.count, "%z", &localTime)
            milliseconds = Int(timeBuffer.millitm)
        #elseif canImport(WASILibc)
            var timestamp = time(nil)
            guard let localTime = unsafe localtime(&timestamp) else {
                return "<unknown>"
            }
            let written = unsafe strftime(&buffer, buffer.count, "%Y-%m-%dT%H:%M:%S", localTime)
            let tzWritten = unsafe strftime(&tzBuffer, tzBuffer.count, "%z", localTime)
            milliseconds = 0
        #else
            var timeSpec = timespec()
            unsafe clock_gettime(CLOCK_REALTIME, &timeSpec)
            var localTime = unsafe tm()
            guard let _ = unsafe localtime_r(&timeSpec.tv_sec, &localTime) else {
                return "<unknown>"
            }
            let written = unsafe strftime(&buffer, buffer.count, "%Y-%m-%dT%H:%M:%S", &localTime)
            let tzWritten = unsafe strftime(&tzBuffer, tzBuffer.count, "%z", &localTime)
            milliseconds = Int(timeSpec.tv_nsec) / 1_000_000
        #endif
        let dateTime = Self.text(buffer.prefix(written))
        let timeZone = Self.text(tzBuffer.prefix(tzWritten))
        switch precision {
        case .seconds:
            return "\(dateTime)\(timeZone)"

        case .milliseconds:
            return "\(dateTime).\(Self.zeroPadded(milliseconds))\(timeZone)"
        }
    }

    private static func text(_ characters: ArraySlice<CChar>) -> String {
        characters.withUnsafeBytes { bytes in unsafe String(decoding: bytes, as: UTF8.self) }
    }

    internal static func zeroPadded(_ milliseconds: Int) -> String {
        if milliseconds < 10 {
            return "00\(milliseconds)"
        } else if milliseconds < 100 {
            return "0\(milliseconds)"
        } else {
            return "\(milliseconds)"
        }
    }
}
