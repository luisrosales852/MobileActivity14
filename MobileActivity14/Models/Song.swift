//
//  Song.swift
//  MobileActivity14
//

import Foundation

// a song
struct Song: Identifiable, Codable, Equatable {
    let id: Int
    var title: String
    var artist: String
    var album: String
    var releaseYear: Int
}

// what the form sends (a song without the id)
struct SongDraft: Codable, Equatable {
    var title: String
    var artist: String
    var album: String
    var releaseYear: Int
}
