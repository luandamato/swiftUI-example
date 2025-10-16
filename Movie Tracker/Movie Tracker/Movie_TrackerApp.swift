//
//  Movie_TrackerApp.swift
//  Movie Tracker
//
//  Created by Luan Damato on 31/07/25.
//

import SwiftUI

@main
struct Movie_TrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
