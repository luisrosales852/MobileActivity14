//
//  PinnedCertificateDelegate.swift
//  MobileActivity14
//

import CryptoKit
import Foundation

// certificate pinning (activity 11)
// it only connects if iOS trusts the certificate (our CA) and its sha256 is the pinned one
// nonisolated because URLSession calls this in a background thread
nonisolated final class PinnedCertificateDelegate: NSObject, URLSessionDelegate {
    private let pinnedHashes: Set<String>

    init(pinnedHashes: Set<String>) {
        self.pinnedHashes = pinnedHashes
        super.init()
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let serverTrust = challenge.protectionSpace.serverTrust else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        if isTrustedAndPinned(serverTrust) {
            completionHandler(.useCredential, URLCredential(trust: serverTrust))
        } else {
            completionHandler(.cancelAuthenticationChallenge, nil)
        }
    }

    private func isTrustedAndPinned(_ serverTrust: SecTrust) -> Bool {
        guard SecTrustEvaluateWithError(serverTrust, nil),
              let certificates = SecTrustCopyCertificateChain(serverTrust) as? [SecCertificate],
              let serverCertificate = certificates.first else {
            return false
        }
        return pinnedHashes.contains(sha256Base64(of: serverCertificate))
    }

    private func sha256Base64(of certificate: SecCertificate) -> String {
        let certificateData = SecCertificateCopyData(certificate) as Data
        return Data(SHA256.hash(data: certificateData)).base64EncodedString()
    }
}
