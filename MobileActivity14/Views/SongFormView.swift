//
//  SongFormView.swift
//  MobileActivity14
//

import SwiftUI

// same form for adding and editing
struct SongFormView: View {
    @Bindable var viewModel: SongsViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Song") {
                    TextField("Title", text: $viewModel.title)
                    TextField("Artist", text: $viewModel.artist)
                    TextField("Album (optional)", text: $viewModel.album)
                    TextField("Release year", text: $viewModel.releaseYear)
                        .keyboardType(.numberPad)
                }

                if let formErrorMessage = viewModel.formErrorMessage {
                    Section {
                        ErrorMessageView(message: formErrorMessage)
                    }
                }
            }
            .navigationTitle(viewModel.formTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.closeForm()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await viewModel.saveForm() }
                    }
                    .disabled(viewModel.isSaving)
                }
            }
            .interactiveDismissDisabled(viewModel.isSaving)
        }
    }
}
