//
//  RootView.swift
//  MobileActivity14
//

import SwiftUI

// shows the login or the songs list
struct RootView: View {
    let authViewModel: AuthViewModel
    let songsViewModel: SongsViewModel

    var body: some View {
        if authViewModel.isLoggedIn {
            SongListView(viewModel: songsViewModel, onLogOut: authViewModel.logOut)
        } else {
            LoginView(viewModel: authViewModel)
        }
    }
}
