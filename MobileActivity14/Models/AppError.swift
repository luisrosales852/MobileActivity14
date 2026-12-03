//
//  AppError.swift
//  MobileActivity14
//

import Foundation

// errors the user can see, each one with its message
enum AppError: Error, Equatable {
    case validation(String)
    case invalidCredentials
    case sessionExpired
    case noConnection
    case timeout
    case untrustedServer
    case notFound
    case tooManyRequests
    case server(statusCode: Int)
    case invalidResponse
    case unexpected

    // turns any error into an AppError
    init(_ error: Error) {
        self = (error as? AppError) ?? .unexpected
    }

    var message: String {
        switch self {
        case .validation(let message):
            message
        case .invalidCredentials:
            "The email or password is incorrect."
        case .sessionExpired:
            "Your session expired, please log in again."
        case .noConnection:
            "Could not reach the server. Check your connection and that you are on the campus network or VPN."
        case .timeout:
            "The server took too long to respond. Please try again."
        case .untrustedServer:
            "The server's certificate could not be verified, so the connection was blocked for your security."
        case .notFound:
            "That song no longer exists. It may have been deleted."
        case .tooManyRequests:
            "Too many attempts. Wait a moment and try again."
        case .server(let statusCode):
            "The server had a problem (error \(statusCode)). Please try again later."
        case .invalidResponse:
            "The server sent a response the app could not understand."
        case .unexpected:
            "Something unexpected happened. Please try again."
        }
    }
}
