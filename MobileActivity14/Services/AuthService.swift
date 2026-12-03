//
//  AuthService.swift
//  MobileActivity14
//

import Foundation

// login and logout, the view model only uses this protocol
protocol AuthService {
    func logIn(email: String, password: String) async throws
    func logOut()
}

// part 1: checks the user locally, no internet
final class InMemoryAuthService: AuthService {
    static let demoEmail = "admin@songs.com"
    static let demoPassword = "Password123"

    func logIn(email: String, password: String) async throws {
        guard email.lowercased() == Self.demoEmail, password == Self.demoPassword else {
            throw AppError.invalidCredentials
        }
    }

    func logOut() {}
}

// part 2: calls POST /login and saves the token in memory
final class APIAuthService: AuthService {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func logIn(email: String, password: String) async throws {
        let credentials = LoginRequest(email: email, password: password)
        let response: LoginResponse = try await apiClient.send(.post, "login", body: credentials, requiresAuth: false)
        apiClient.token = response.token
    }

    func logOut() {
        apiClient.token = nil
    }
}

private struct LoginRequest: Encodable {
    let email: String
    let password: String
}

private struct LoginResponse: Decodable {
    let token: String
}
