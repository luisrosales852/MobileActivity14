//
//  AuthViewModel.swift
//  MobileActivity14
//

import Foundation
import Observation

// login screen and if the user is logged in or not
@Observable
final class AuthViewModel {
    var email = ""
    var password = ""
    var errorMessage: String?
    private(set) var isLoggedIn = false
    private(set) var isLoading = false

    private let authService: AuthService

    init(authService: AuthService) {
        self.authService = authService
    }

    func logIn() async {
        errorMessage = nil
        do {
            try validateCredentials()
            isLoading = true
            defer { isLoading = false }
            try await authService.logIn(email: trimmedEmail, password: password)
            password = ""
            isLoggedIn = true
        } catch {
            errorMessage = AppError(error).message
        }
    }

    func logOut() {
        authService.logOut()
        isLoggedIn = false
    }

    // called when the token expired
    func expireSession() {
        logOut()
        errorMessage = AppError.sessionExpired.message
    }

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func validateCredentials() throws {
        guard !trimmedEmail.isEmpty else {
            throw AppError.validation("The email is required.")
        }
        guard trimmedEmail.contains("@"), trimmedEmail.contains(".") else {
            throw AppError.validation("Enter a valid email, for example name@example.com.")
        }
        guard !password.isEmpty else {
            throw AppError.validation("The password is required.")
        }
    }
}
