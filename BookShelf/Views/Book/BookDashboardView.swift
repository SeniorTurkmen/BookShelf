import SwiftUI

struct BookDashboardView: View {
    @State private var viewModel = BookDashboardViewModel()
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                LiquidBackground()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {
                        
                        if !viewModel.searchText.isEmpty {
                            // MARK: SEARCH RESULTS
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Search Results")
                                    .font(.title2.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal)
                                
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                        .frame(maxWidth: .infinity, minHeight: 200)
                                } else {
                                    LazyVGrid(columns: columns, spacing: 16) {
                                        ForEach(viewModel.searchResults) { book in
                                            NavigationLink(destination: BookDetailView(book: book)) {
                                                GridBookCellView(book: book)
                                            }
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        } else {
                            // MARK: RECOMMENDATIONS
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Discover")
                                    .font(.title2.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal)
                                
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                        .frame(maxWidth: .infinity)
                                } else {
                                    LazyVGrid(columns: columns, spacing: 16) {
                                        ForEach(viewModel.recommendations) { book in
                                            NavigationLink(destination: BookDetailView(book: book)) {
                                                GridBookCellView(book: book)
                                            }
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("BookShelf")
            .searchable(text: $viewModel.searchText, placement: .toolbar, prompt: "Search books...")
            .onSubmit(of: .search) {
                Task {
                    await viewModel.performSearch()
                }
            }
            .task {
                viewModel.loadDashboard()
            }
            // Refresh dashboard when returning from Detail View (in case user added book)
            .onAppear {
                viewModel.loadDashboard()
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    BookDashboardView()
}
