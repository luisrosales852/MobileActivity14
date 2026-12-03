//
//  SongsViewModel.swift
//  MobileActivity14
//

import Foundation
import Observation

// handles the songs list and the add/edit form
@Observable
final class SongsViewModel {
    // list
    private(set) var songs: [Song] = []
    private(set) var isLoading = false
    var errorMessage: String?

    // form
    var isFormPresented = false
    var title = ""
    var artist = ""
    var album = ""
    var releaseYear = ""
    var formErrorMessage: String?
    private(set) var isSaving = false
    private var editingSongID: Int?

    private let songService: SongService
    private let onSessionExpired: () -> Void
    private static let validYears = 1900...Calendar.current.component(.year, from: Date())

    init(songService: SongService, onSessionExpired: @escaping () -> Void) {
        self.songService = songService
        self.onSessionExpired = onSessionExpired
    }

    // for showing the error alert
    var isShowingError: Bool {
        get { errorMessage != nil }
        set { if !newValue { errorMessage = nil } }
    }

    var formTitle: String {
        editingSongID == nil ? "New Song" : "Edit Song"
    }

    // text under the title, like "Queen · A Night at the Opera · 1975"
    func details(for song: Song) -> String {
        let parts = [song.artist, song.album, String(song.releaseYear)]
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }


    func loadSongs() async {
        isLoading = true
        defer { isLoading = false }
        do {
            songs = try await songService.fetchSongs()
        } catch {
            errorMessage = message(for: error)
        }
    }

    func delete(_ song: Song) async {
        do {
            try await songService.deleteSong(id: song.id)
            songs.removeAll { $0.id == song.id }
        } catch {
            errorMessage = message(for: error)
        }
    }

    // empty form to add, filled form to edit
    func showForm(for song: Song? = nil) {
        editingSongID = song?.id
        title = song?.title ?? ""
        artist = song?.artist ?? ""
        album = song?.album ?? ""
        releaseYear = song?.releaseYear.description ?? ""
        formErrorMessage = nil
        isFormPresented = true
    }

    func closeForm() {
        isFormPresented = false
    }

    func saveForm() async {
        formErrorMessage = nil
        do {
            let draft = try validatedDraft()
            isSaving = true
            defer { isSaving = false }
            let savedSong = try await save(draft)
            replaceOrAppend(savedSong)
            closeForm()
        } catch {
            formErrorMessage = message(for: error)
        }
    }

    private func save(_ draft: SongDraft) async throws -> Song {
        if let editingSongID {
            return try await songService.updateSong(id: editingSongID, with: draft)
        }
        return try await songService.createSong(draft)
    }

    private func replaceOrAppend(_ song: Song) {
        if let index = songs.firstIndex(where: { $0.id == song.id }) {
            songs[index] = song
        } else {
            songs.append(song)
        }
    }

    private func validatedDraft() throws -> SongDraft {
        let cleanTitle = trimmed(title)
        let cleanArtist = trimmed(artist)
        guard !cleanTitle.isEmpty else {
            throw AppError.validation("The title is required.")
        }
        guard !cleanArtist.isEmpty else {
            throw AppError.validation("The artist is required.")
        }
        let year = try validatedReleaseYear()
        return SongDraft(title: cleanTitle, artist: cleanArtist, album: trimmed(album), releaseYear: year)
    }

    private func validatedReleaseYear() throws -> Int {
        let text = trimmed(releaseYear)
        guard !text.isEmpty else {
            throw AppError.validation("The release year is required.")
        }
        guard let year = Int(text) else {
            throw AppError.validation("The release year must be a number, for example 1999.")
        }
        guard Self.validYears.contains(year) else {
            throw AppError.validation(
                "The release year must be between \(Self.validYears.lowerBound) and \(Self.validYears.upperBound)."
            )
        }
        return year
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // gets the error message, if the token expired it goes back to login
    private func message(for error: Error) -> String {
        let appError = AppError(error)
        if appError == .sessionExpired {
            onSessionExpired()
        }
        return appError.message
    }
}
