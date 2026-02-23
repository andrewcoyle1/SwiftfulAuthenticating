import Testing
import SwiftUI
import Foundation
@testable import SwiftfulAuthenticating

@MainActor
struct AuthManagerTests {

    // MARK: - Initialization

    @Test("existingSignedIn: AuthManager initializes with authenticated user")
    func testInitializationExistingSignedIn() async throws {
        let authService = MockAuthService(scenario: .existingSignedIn)
        let authManager = AuthManager(service: authService)
        #expect(authManager.auth != nil)
        #expect(authManager.auth?.isAnonymous == false)
    }

    @Test("existingSignedOut: AuthManager initializes with nil auth")
    func testInitializationExistingSignedOut() async throws {
        let authService = MockAuthService(scenario: .existingSignedOut)
        let authManager = AuthManager(service: authService)
        #expect(authManager.auth == nil)
    }

    @Test("newAnonymous: AuthManager initializes with nil auth")
    func testInitializationNewAnonymous() async throws {
        let authService = MockAuthService(scenario: .newAnonymous)
        let authManager = AuthManager(service: authService)
        #expect(authManager.auth == nil)
    }

    // MARK: - Sign In

    @Test("existingSignedOut: AuthManager signs in as existing non-anonymous user")
    func testSignInExistingSignedOut() async throws {
        let authService = MockAuthService(scenario: .existingSignedOut)
        let authManager = AuthManager(service: authService)

        let result = try await authManager.signIn(option: .apple)

        #expect(result.isNewUser == false)
        #expect(result.user.isAnonymous == false)
        #expect(authManager.auth != nil)
    }

    @Test("newAnonymous: AuthManager signs in as new anonymous user")
    func testSignInNewAnonymous() async throws {
        let authService = MockAuthService(scenario: .newAnonymous)
        let authManager = AuthManager(service: authService)

        let result = try await authManager.signIn(option: .anonymous)

        #expect(result.isNewUser == true)
        #expect(result.user.isAnonymous == true)
        #expect(authManager.auth != nil)
    }

    @Test("AuthManager handles sign-in failure and logs the error")
    func testSignInFailure() async throws {
        // Fixme: mock isn't testable?
    }

    // MARK: - Sign Out

    @Test("AuthManager signs out successfully")
    func testSignOut() async throws {
        let authService = MockAuthService(scenario: .existingSignedIn)
        let authManager = AuthManager(service: authService)

        try authManager.signOut()

        #expect(authManager.auth == nil)
    }

    // MARK: - Delete Account

    @Test("AuthManager deletes account successfully")
    func testDeleteAccount() async throws {
        let authService = MockAuthService(scenario: .existingSignedIn)
        let authManager = AuthManager(service: authService)

        try await authManager.deleteAccount()

        #expect(authManager.auth == nil)
    }
}
