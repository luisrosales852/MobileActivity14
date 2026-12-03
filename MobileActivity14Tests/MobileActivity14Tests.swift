//
//  MobileActivity14Tests.swift
//  MobileActivity14Tests
//
//  Created by Luis on 02/12/26.
//

import Testing
@testable import MobileActivity14

// the view models run on the main actor so the tests do too
@MainActor
struct MobileActivity14Tests {

    @Test func loginWithEmptyEmailShowsRequiredMessage() async {
        let viewModel = AuthViewModel(authService: InMemoryAuthService())
        viewModel.password = InMemoryAuthService.demoPassword

        await viewModel.logIn()

        #expect(viewModel.isLoggedIn == false)
        #expect(viewModel.errorMessage == "The email is required.")
    }

    @Test func loginWithWrongPasswordShowsInvalidCredentials() async {
        let viewModel = AuthViewModel(authService: InMemoryAuthService())
        viewModel.email = InMemoryAuthService.demoEmail
        viewModel.password = "wrong-password"

        await viewModel.logIn()

        #expect(viewModel.isLoggedIn == false)
        #expect(viewModel.errorMessage == AppError.invalidCredentials.message)
    }

    @Test func savingSongWithoutTitleShowsRequiredMessage() async {
        let viewModel = makeSongsViewModel()
        viewModel.showForm()
        viewModel.artist = "Queen"
        viewModel.releaseYear = "1975"

        await viewModel.saveForm()

        #expect(viewModel.formErrorMessage == "The title is required.")
        #expect(viewModel.isFormPresented)
    }

    @Test func savingValidSongAddsItToTheList() async {
        let viewModel = makeSongsViewModel()
        await viewModel.loadSongs()
        let initialCount = viewModel.songs.count
        viewModel.showForm()
        viewModel.title = "Yellow"
        viewModel.artist = "Coldplay"
        viewModel.releaseYear = "2000"

        await viewModel.saveForm()

        #expect(viewModel.songs.count == initialCount + 1)
        #expect(viewModel.songs.last?.title == "Yellow")
        #expect(viewModel.isFormPresented == false)
    }

    private func makeSongsViewModel() -> SongsViewModel {
        SongsViewModel(songService: InMemorySongService(), onSessionExpired: {})
    }
}
