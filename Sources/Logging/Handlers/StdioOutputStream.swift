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

@safe internal struct StdioOutputStream: TextOutputStream, @unchecked Sendable {
    internal let flushMode: FlushMode
    private let _writeBytes: (UnsafeBufferPointer<UInt8>) -> Void
    private let _flush: () -> Void

    internal init<F>(
        file: F,
        flushMode: FlushMode,
        lock: ((F) -> Void)?,
        unlock: ((F) -> Void)?,
        write: @escaping (UnsafeRawPointer, Int, Int, F) -> Int,
        flush: @escaping (F) -> Int32
    ) {
        self.flushMode = flushMode
        unsafe self._writeBytes = { bytes in
            lock?(file)
            defer { unlock?(file) }
            if let base = bytes.baseAddress, bytes.count > 0 {
                _ = unsafe write(base, 1, bytes.count, file)
            }
        }
        self._flush = { _ = flush(file) }
    }

    internal func write(_ string: String) {
        var string = string
        string.withUTF8 { unsafe _writeBytes($0) }
        if case .always = self.flushMode {
            self.flush()
        }
    }

    internal func flush() {
        self._flush()
    }

    internal static let stderr: StdioOutputStream = {
        #if canImport(Darwin)
            unsafe .standard(Darwin.stderr, lock: flockfile, unlock: funlockfile, write: fwrite, flush: fflush)
        #elseif os(Windows)
            unsafe .standard(CRT.stderr, lock: _lock_file, unlock: _unlock_file, write: fwrite, flush: fflush)
        #elseif canImport(Glibc)
            unsafe .standard(Glibc.stderr, lock: flockfile, unlock: funlockfile, write: fwrite, flush: fflush)
        #elseif canImport(Android)
            unsafe .standard(Android.stderr, lock: flockfile, unlock: funlockfile, write: fwrite, flush: fflush)
        #elseif canImport(Musl)
            unsafe .standard(Musl.stderr, lock: flockfile, unlock: funlockfile, write: fwrite, flush: fflush)
        #elseif canImport(WASILibc)
            unsafe .standard(WASILibc.stderr, lock: nil, unlock: nil, write: fwrite, flush: fflush)
        #else
            #error("Unsupported runtime")
        #endif
    }()

    internal static let stdout: StdioOutputStream = {
        #if canImport(Darwin)
            unsafe .standard(Darwin.stdout, lock: flockfile, unlock: funlockfile, write: fwrite, flush: fflush)
        #elseif os(Windows)
            unsafe .standard(CRT.stdout, lock: _lock_file, unlock: _unlock_file, write: fwrite, flush: fflush)
        #elseif canImport(Glibc)
            unsafe .standard(Glibc.stdout, lock: flockfile, unlock: funlockfile, write: fwrite, flush: fflush)
        #elseif canImport(Android)
            unsafe .standard(Android.stdout, lock: flockfile, unlock: funlockfile, write: fwrite, flush: fflush)
        #elseif canImport(Musl)
            unsafe .standard(Musl.stdout, lock: flockfile, unlock: funlockfile, write: fwrite, flush: fflush)
        #elseif canImport(WASILibc)
            unsafe .standard(WASILibc.stdout, lock: nil, unlock: nil, write: fwrite, flush: fflush)
        #else
            #error("Unsupported runtime")
        #endif
    }()

    internal enum FlushMode {
        case undefined
        case always
    }
}

extension StdioOutputStream {
    private static func standard<F>(
        _ file: F?,
        lock: ((F) -> Void)?,
        unlock: ((F) -> Void)?,
        write: @escaping (UnsafeRawPointer, Int, Int, F) -> Int,
        flush: @escaping (F) -> Int32
    ) -> StdioOutputStream {
        guard let file else { preconditionFailure("The C library has no such standard stream") }
        return unsafe StdioOutputStream(
            file: file,
            flushMode: .always,
            lock: lock,
            unlock: unlock,
            write: write,
            flush: flush
        )
    }
}
