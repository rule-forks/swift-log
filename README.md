# apple-swift-log

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `apple/swift-log`. Not affiliated with `apple`.

The API of Apple's [swift-log](https://github.com/apple/swift-log) 1.18.0, over rule.codes' [log](https://github.com/rule-codes/log) and [lock](https://github.com/rule-codes/lock).

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The modules are still `Logging` and `InMemoryLogging`, and Apple's own tests pass against it, unchanged.

| Apple's name | What gives it here |
|---|---|
| The order of `Logger.Level` | `Log.Level` of rule.codes' log. The names and their text are Apple's |
| Whether two entries of `InMemoryLogHandler` hold the same error | `Log.Failure` of rule.codes' log: one type and one text |
| What `LoggingSystem` and `InMemoryLogHandler` keep for all threads | `Lock` of rule.codes' lock, which holds the value it guards. Apple's package has a lock and a read-write lock of its own over the C library |
| `Logger`, `LogHandler`, `LogEvent`, `Logger.MetadataValue` and its attributes, `Logger.MetadataProvider`, `withLogger` | Apple's code. `Log.Logger` and `Log.Handler` of rule.codes' log have another model: there the logger holds the least level and the metadata and a handler only takes records, and here the handler holds both; and `Log.Value` has no case for any `CustomStringConvertible` |
| `StreamLogHandler`, `MultiplexLogHandler`, `SwiftLogNoOpLogHandler` | Apple's code. The line it writes, with the local time, and its use of the C library's `stdout` and `stderr`, which keep their order with `print`, are Apple's choices; `Log Stream` of rule.codes' log writes another line |
| `Lock` | not public, and used by Apple's tests only |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-log", from: "1.18.0")
.product(name: "Logging", package: "swift-log")

// This fork
.package(url: "https://github.com/rule-forks/apple-swift-log", branch: "main")
.product(name: "Logging", package: "apple-swift-log")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. Where another dependency still takes `https://github.com/apple/swift-log`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, and packages such as swift-service-lifecycle write it so; both lines cover both:

```sh
swift package config set-mirror --original https://github.com/apple/swift-log --mirror https://github.com/rule-forks/apple-swift-log
swift package config set-mirror --original https://github.com/apple/swift-log.git --mirror https://github.com/rule-forks/apple-swift-log
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 that also takes swift-service-lifecycle proved these lines on 24 December 2026: with both lines it builds and writes the same log as with Apple's package, and without them SwiftPM refuses two packages with the same modules.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. The code for Windows, Android, Musl and WebAssembly is Apple's and is not checked here.

The traits are Apple's, and none is on by default: `MaxLogLevelDebug`, `MaxLogLevelInfo`, `MaxLogLevelNotice`, `MaxLogLevelWarning`, `MaxLogLevelError`, `MaxLogLevelCritical` and `MaxLogLevelNone` each compile out the levels below the one they name. Apple's tests are written for no trait: with one on they fail in Apple's package too.

The fork's own tests, in `Fork Tests`, cover what Apple's tests do not reach: every ASCII character in a line, the order of each pair of levels, equal errors, typed errors through `withLogger`, and the providers of a multiplexed handler. They pass against Apple's 1.18.0 too.

No rule.codes package depends on this one.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, tests, documentation and the code marked above as Apple's are Apple's and the Swift Logging API project authors', under the Apache 2.0 licence in `LICENSE-APACHE`, with their notice in `NOTICE`. Each file that comes from the upstream keeps its header, and a changed one says so.
