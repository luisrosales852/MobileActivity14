//
//  AppConfiguration.swift
//  MobileActivity14
//

import Foundation

// settings of the app
enum AppConfiguration {
    // true = data in memory, false = use the API on the VM
    static let useInMemoryData = false

    // url of the API (nginx with https)
    static let apiBaseURL = makeURL("https://10.14.255.81")

    // sha256 of the server certificate, for pinning
    // got it with: openssl x509 -in server.crt -outform der | openssl dgst -sha256 -binary | base64
    static let pinnedCertificateHashes: Set<String> = [
        "jUO28K6e+mhVbzsNF54OnKTI5X8zNG0FVz0bSh+emHA="
    ]

    private static func makeURL(_ string: String) -> URL {
        guard let url = URL(string: string) else {
            preconditionFailure("AppConfiguration has an invalid URL: \(string)")
        }
        return url
    }
}
