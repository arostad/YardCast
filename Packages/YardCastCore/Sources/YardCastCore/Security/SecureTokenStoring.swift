import Foundation

/// Token storage abstraction — production uses Keychain; tests inject an in-memory store.
public protocol SecureTokenStoring: Sendable {
    func loadToken() throws -> String?
    func saveToken(_ token: String?) throws
}

public struct InMemorySecureTokenStore: SecureTokenStoring {
    private let lock = NSLock()
    private nonisolated(unsafe) var token: String?

    public init(token: String? = nil) {
        self.token = token
    }

    public func loadToken() throws -> String? {
        lock.lock()
        defer { lock.unlock() }
        return token
    }

    public func saveToken(_ token: String?) throws {
        lock.lock()
        defer { lock.unlock() }
        self.token = token
    }
}