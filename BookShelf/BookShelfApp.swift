//
//  BookShelfApp.swift
//  BookShelf
//
//  Created by Mustafa Türkmen on 8.12.2025.
//

import SwiftUI
import CoreData

import FirebaseCore

@main
struct BookShelfApp: App {
    @State private var authManager: AuthManager
    @State private var loaderManager = LoaderManager()
    
    init() {
        FirebaseApp.configure()
        _authManager = State(initialValue: AuthManager())
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                Group {
                    if authManager.userSession != nil {
                        MainContainerView()
                            .transition(.opacity)
                    } else {
                        LoginView()
                            .transition(.opacity)
                    }
                }
                .environment(authManager)
                .environment(loaderManager)
                .animation(.easeInOut, value: authManager.userSession)
                
                if loaderManager.isLoading {
                    GlassLoadingView()
                        .zIndex(2)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut, value: loaderManager.isLoading)
        }
    }
}
