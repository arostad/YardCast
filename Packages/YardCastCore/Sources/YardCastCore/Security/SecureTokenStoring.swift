import Foundation
import os

/// Token storage abstraction — production uses Keychain; tests inject an in-memory store.
public protocol SecureTokenStoring: Sendable {
    func loadToken() throws -> String?
    func saveToken(_ token: String?) throws
}

public final class InMemorySecureTokenStore: SecureTokenStoring, @unchecked Sendable {
    private let lock = OSAllocatedUnfairLock()
    private var token: String?

    public init(token: String? = nil) {
        self.token = token
    }

    public func loadToken() throws -> String? {
        lock.withLock { token }
    }

    public func saveToken(_ newToken: String?) throws {
        lock.withLock {
            token = newToken
        }
    }
}