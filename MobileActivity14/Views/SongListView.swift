//
//  SongListView.swift
//  MobileActivity14
//

import SwiftUI

struct SongListView: View {
    @Bindable var viewModel: SongsViewModel
    let onLogOut: () -> Void

    var body: some View {
        NavigationStack {
            List(viewModel.songs) { song in
                row(for: song)
            }
            .overlay { emptyOrLoadingState }
            .navigationTitle("My Songs")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Log Out", action: onLogOut)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add Song", systemImage: "plus") {
                        viewModel.showForm()
                    }
                }
            }
            .task { await viewModel.loadSongs() }
            .refreshable { await viewModel.loadSongs() }
            .sheet(isPresented: $viewModel.isFormPresented) {
                SongFormView(viewModel: viewModel)
            }
            .alert("Something went wrong", isPresented: $viewModel.isShowingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // tap to edit, swipe to delete
    private func row(for song: Song) -> some View {
        Button {
            viewModel.showForm(for: song)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(song.title)
                    .font(.headline)
                Text(viewModel.details(for: song))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .foregroundStyle(.primary)
        .swipeActions {
            Button("Delete", systemImage: "trash", role: .destructive) {
                Task { await viewModel.delete(song) }
            }
        }
    }

    @ViewBuilder
    private var emptyOrLoadingState: some View {
        if viewModel.isLoading && viewModel.songs.isEmpty {
            ProgressView("Loading songs…")
        } else if viewModel.songs.isEmpty {
            ContentUnavailableView(
                "No songs yet",
                systemImage: "music.note.list",
                description: Text("Tap + to add your first song.")
            )
        }
    }
}

#Preview {
    SongListView(
        viewModel: SongsViewModel(songService: InMemorySongService(), onSessionExpired: {}),
        onLogOut: {}
    )
}
