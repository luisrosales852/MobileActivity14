//
//  MobileActivity14App.swift
//  MobileActivity14
//
//  Created by Luis on 02/12/26.
//

import SwiftUI

@main
struct MobileActivity14App: App {
    private let authViewModel: AuthViewModel
    private let songsViewModel: SongsViewModel

    init() {
        let (authService, songService) = Self.makeServices()
        let authViewModel = AuthViewModel(authService: authService)
        self.authViewModel = authViewModel
        self.songsViewModel = SongsViewModel(songService: songService, onSessionExpired: authViewModel.expireSession)
    }

    var body: some Scene {
        WindowGroup {
            RootView(authViewModel: authViewModel, songsViewModel: songsViewModel)
        }
    }

    // here it picks in-memory data (part 1) or the real API (part 2)
    private static func makeServices() -> (AuthService, SongService) {
        if AppConfiguration.useInMemoryData {
            return (InMemoryAuthService(), InMemorySongService())
        }
        let apiClient = APIClient(
            baseURL: AppConfiguration.apiBaseURL,
            pinnedCertificateHashes: AppConfiguration.pinnedCertificateHashes
        )
        return (APIAuthService(apiClient: apiClient), APISongService(apiClient: apiClient))
    }
}
