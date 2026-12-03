//
//  SongService.swift
//  MobileActivity14
//

import Foundation

// CRUD of songs, the view model only uses this protocol
protocol SongService {
    func fetchSongs() async throws -> [Song]
    func createSong(_ draft: SongDraft) async throws -> Song
    func updateSong(id: Int, with draft: SongDraft) async throws -> Song
    func deleteSong(id: Int) async throws
}

final class InMemorySongService: SongService {
    private var songs: [Song] = [
        Song(id: 1, title: "Bohemian Rhapsody", artist: "Queen", album: "A Night at the Opera", releaseYear: 1975),
        Song(id: 2, title: "Clocks", artist: "Coldplay", album: "A Rush of Blood to the Head", releaseYear: 2002)
    ]
    private var nextID = 3

    func fetchSongs() async throws -> [Song] {
        songs
    }

    func createSong(_ draft: SongDraft) async throws -> Song {
        let song = makeSong(id: nextID, from: draft)
        nextID += 1
        songs.append(song)
        return song
    }

    func updateSong(id: Int, with draft: SongDraft) async throws -> Song {
        let index = try indexOfSong(id: id)
        songs[index] = makeSong(id: id, from: draft)
        return songs[index]
    }

    func deleteSong(id: Int) async throws {
        let index = try indexOfSong(id: id)
        songs.remove(at: index)
    }

    private func indexOfSong(id: Int) throws -> Int {
        guard let index = songs.firstIndex(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        return index
    }

    private func makeSong(id: Int, from draft: SongDraft) -> Song {
        Song(id: id, title: draft.title, artist: draft.artist, album: draft.album, releaseYear: draft.releaseYear)
    }
}

final class APISongService: SongService {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchSongs() async throws -> [Song] {
        try await apiClient.send(.get, "songs")
    }

    func createSong(_ draft: SongDraft) async throws -> Song {
        try await apiClient.send(.post, "songs", body: draft)
    }

    func updateSong(id: Int, with draft: SongDraft) async throws -> Song {
        try await apiClient.send(.put, "songs/\(id)", body: draft)
    }

    func deleteSong(id: Int) async throws {
        try await apiClient.sendWithoutResponse(.delete, "songs/\(id)")
    }
}
