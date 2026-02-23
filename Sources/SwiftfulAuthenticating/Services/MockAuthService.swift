//
//  MockAuthService.swift
//  SwiftfulAuthenticating
//
//  Created by Nick Sarno on 9/28/24.
//

import SwiftUI

public enum MockScenario {
    case newAnonymous
    case existingSignedOut
    case existingSignedIn
}

@MainActor
public class MockAuthService: AuthService {
    @Published private(set) var currentUser: UserAuthInfo?
    private let scenario: MockScenario

    public init(scenario: MockScenario = .existingSignedOut) {
        self.scenario = scenario
        switch scenario {
        case .newAnonymous, .existingSignedOut:
            self.currentUser = nil
        case .existingSignedIn:
            self.currentUser = UserAuthInfo.mock(isAnonymous: false)
        }
    }

    public func getAuthenticatedUser() -> UserAuthInfo? {
        currentUser
    }

    public func addAuthenticatedUserListener() -> AsyncStream<UserAuthInfo?> {
        AsyncStream { continuation in
            let task = Task {
                for await value in $currentUser.values {
                    continuation.yield(value)
                }
                continuation.finish()
            }

            continuation.onTermination = { @Sendable _ in
                task.cancel()
            }
        }
    }
    
    public func removeAuthenticatedUserListener() {
        
    }

    public func signOut() throws {
        currentUser = nil
    }

    public func signIn(option: SignInOption) async throws -> (user: UserAuthInfo, isNewUser: Bool) {
        switch scenario {
        case .newAnonymous:
            let user = UserAuthInfo.mock(isAnonymous: true)
            currentUser = user
            return (user, true)
        case .existingSignedOut, .existingSignedIn:
            let user = UserAuthInfo.mock(isAnonymous: false)
            currentUser = user
            return (user, false)
        }
    }
    
    public func deleteAccount() async throws {
        currentUser = nil
    }

    public func deleteAccountWithReauthentication(option: SignInOption, revokeToken: Bool, performDeleteActionsBeforeAuthIsDeleted: () async throws -> Void) async throws {
        try await performDeleteActionsBeforeAuthIsDeleted()
        currentUser = nil
    }

}
