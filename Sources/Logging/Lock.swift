internal import Synchronization

package final class Lock: Sendable {
    private let held = Atomic<Bool>(false)

    package init() {}
}

extension Lock {
    package func withLock<Value, Failure: Swift.Error>(
        _ body: () throws(Failure) -> Value
    ) throws(Failure) -> Value {
        lock()
        defer { unlock() }
        return try body()
    }

    package func withLockVoid<Failure: Swift.Error>(_ body: () throws(Failure) -> Void) throws(Failure) {
        try withLock(body)
    }
}

extension Lock {

    package func lock() {
        while held.exchange(true, ordering: .acquiring) {}
    }

    package func unlock() {
        held.store(false, ordering: .releasing)
    }
}
