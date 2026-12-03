//
//  APIClient.swift
//  MobileActivity14
//

import Foundation
import os

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

// does all the http requests (adds the token and handles the errors)
final class APIClient {
    // token from /login, only saved in memory (not in UserDefaults)
    var token: String?

    private let baseURL: URL
    private let session: URLSession
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let logger = Logger(subsystem: "MobileActivity14", category: "APIClient")

    init(baseURL: URL, pinnedCertificateHashes: Set<String>) {
        self.baseURL = baseURL
        self.session = URLSession(
            configuration: .ephemeral,
            delegate: PinnedCertificateDelegate(pinnedHashes: pinnedCertificateHashes),
            delegateQueue: nil
        )
        // the API uses snake_case and swift uses camelCase
        encoder.keyEncodingStrategy = .convertToSnakeCase
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    // sends a request and decodes the json
    func send<Response: Decodable>(
        _ method: HTTPMethod,
        _ path: String,
        body: (any Encodable)? = nil,
        requiresAuth: Bool = true
    ) async throws -> Response {
        let data = try await sendRequest(method, path, body: body, requiresAuth: requiresAuth)
        return try decode(data)
    }

    // for DELETE, it doesn't return anything
    func sendWithoutResponse(_ method: HTTPMethod, _ path: String) async throws {
        _ = try await sendRequest(method, path, body: nil, requiresAuth: true)
    }

    private func sendRequest(
        _ method: HTTPMethod,
        _ path: String,
        body: (any Encodable)?,
        requiresAuth: Bool
    ) async throws -> Data {
        let request = try makeRequest(method, path, body: body, requiresAuth: requiresAuth)
        let (data, response) = try await perform(request)
        guard (200..<300).contains(response.statusCode) else {
            throw appError(forStatusCode: response.statusCode, data: data, requiresAuth: requiresAuth)
        }
        return data
    }

    private func makeRequest(
        _ method: HTTPMethod,
        _ path: String,
        body: (any Encodable)?,
        requiresAuth: Bool
    ) throws -> URLRequest {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body {
            request.httpBody = try encoder.encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        if requiresAuth {
            guard let token else { throw AppError.sessionExpired }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw AppError.invalidResponse
            }
            return (data, httpResponse)
        } catch let urlError as URLError {
            logger.error("Request failed: \(urlError.localizedDescription)")
            throw appError(for: urlError)
        }
    }

    private func decode<Response: Decodable>(_ data: Data) throws -> Response {
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            logger.error("Could not decode response: \(error.localizedDescription)")
            throw AppError.invalidResponse
        }
    }

    private func appError(for urlError: URLError) -> AppError {
        switch urlError.code {
        case .timedOut:
            return .timeout
        case .cancelled,
             .secureConnectionFailed,
             .serverCertificateUntrusted,
             .serverCertificateHasUnknownRoot,
             .serverCertificateHasBadDate,
             .serverCertificateNotYetValid:
            // cancelled = the pinning delegate rejected the certificate
            return .untrustedServer
        default:
            return .noConnection
        }
    }

    private func appError(forStatusCode statusCode: Int, data: Data, requiresAuth: Bool) -> AppError {
        switch statusCode {
        case 401, 403:
            // 401 in /login = wrong password, anywhere else = the token expired
            return requiresAuth ? .sessionExpired : .invalidCredentials
        case 404:
            return .notFound
        case 400, 422:
            return .validation(serverMessage(in: data) ?? "The server rejected the data. Check the fields and try again.")
        case 429:
            return .tooManyRequests
        default:
            return .server(statusCode: statusCode)
        }
    }

    // FastAPI sends errors like {"detail": "..."}
    private func serverMessage(in data: Data) -> String? {
        (try? decoder.decode(ServerErrorBody.self, from: data))?.detail
    }
}

private struct ServerErrorBody: Decodable {
    let detail: String
}
