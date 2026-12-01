//
//  HomeView.swift
//  Scoopbook
//
//  Created by Ava McCann on 12/1/26.
//

import SwiftUI
import FirebaseAuth

// HomeView is the screen a signed-in user sees.
// For now it is a placeholder with a Sign Out button. Step 4 grows it into the map screen.
struct HomeView: View {
    var body: some View {
        NavigationStack {
            Text("Welcome to Scoopbook")
                .font(.title)
                .navigationTitle("Scoopbook")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Sign Out") {
                            signOut()
                        }
                    }
                }
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut() // ContentView hears this and switches back to LoginView by itself
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }
}

#Preview {
    HomeView()
}
