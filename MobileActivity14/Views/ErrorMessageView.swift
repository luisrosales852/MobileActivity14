//
//  ErrorMessageView.swift
//  MobileActivity14
//

import SwiftUI

// red error message (used in login and in the form)
struct ErrorMessageView: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.callout)
            .foregroundStyle(.red)
    }
}
