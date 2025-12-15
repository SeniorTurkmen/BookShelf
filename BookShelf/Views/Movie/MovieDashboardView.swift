import SwiftUI

struct MovieDashboardView: View {
    @State private var viewModel = MovieDashboardViewModel()
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                LiquidBackground()
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(viewModel.isSearchShowup ? "Search Results" : "Popular Movies")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .padding(.horizontal)
                        
                        if viewModel.isLoading && viewModel.movies.isEmpty {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity,  minHeight: 200)
                        } else {
                            LazyVGrid(columns: columns, spacing: 20) {
                                ForEach(viewModel.movies) { movie in
                                    if let id = movie.id {
                                        NavigationLink(destination: MovieDetailView(movieId: id)) {
                                            MovieCellView(movie: movie)
                                                .onAppear {
                                                    if movie == viewModel.movies.last {
                                                        Task {
                                                            await viewModel.loadMore()
                                                        }
                                                    }
                                                }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                
                                if viewModel.isLoading && !viewModel.movies.isEmpty {
                                   ProgressView()
                                       .tint(.white)
                                       .gridCellColumns(2)
                                       .padding()
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Movies")
            .searchable(text: $viewModel.searchText,placement: .toolbar, prompt: "Search movies...")
            .onSubmit(of: .search) {
                Task {
                    await viewModel.performSearch(reset: true)
                }
            }
            .onChange(of: viewModel.searchText) { oldValue, newValue in
                if newValue.isEmpty {
                    Task {
                        await viewModel.fetchPopular(reset: true)
                    }
                }
            }
            .onAppear {
                if viewModel.movies.isEmpty {
                    Task {
                        await viewModel.fetchPopular(reset: true)
                    }
                }
            }
        }
    }
}


#Preview {
    MovieDashboardView()
}
