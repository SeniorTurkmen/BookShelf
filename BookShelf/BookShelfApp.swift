//
//  BookShelfApp.swift
//  BookShelf
//
//  Created by Mustafa Türkmen on 8.12.2025.
//

import SwiftUI
import CoreData

@main
struct BookShelfApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
