//
//  ScoopbookApp.swift
//  Scoopbook
//
//  Created by Ava McCann on 11/30/26.
//

import SwiftUI
import GooglePlacesSwift
import FirebaseCore

@main
struct ScoopbookApp: App {

    // init runs once, when the app launches, before any screen is shown.
    init() {
        FirebaseApp.configure() // connects this app to YOUR Firebase project, using GoogleService-Info.plist
        let _ = PlacesClient.provideAPIKey(Secrets.googleMapsAPIKey)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
