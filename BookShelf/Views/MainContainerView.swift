import SwiftUI

struct MainContainerView: View {
    @State private var selectedTab: Int = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            BookDashboardView()
                .tabItem {
                    Label("Books", systemImage: "book.fill")
                }
                .tag(0)
            
            MovieDashboardView()
                .tabItem {
                    Label("Movies", systemImage: "film.fill")
                }
                .tag(1)
            
            TVDashboardView()
                .tabItem {
                    Label("TV Series", systemImage: "tv.fill")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(3)

            
        }
    }
}

#Preview {
    MainContainerView()
        .environment(AuthManager())
        .environment(LoaderManager()) 
}
