import SwiftUI

struct TVDashboardView: View {
    @State private var viewModel = TVDashboardViewModel()
    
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
                        Text(viewModel.isSearchShowUp ? "Search Results" : "Popular TV Series")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .padding(.horizontal)
                        
                        if viewModel.isLoading && viewModel.tvSeries.isEmpty {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity,  minHeight: 200)
                        } else {
                            LazyVGrid(columns: columns, spacing: 20) {
                                ForEach(viewModel.tvSeries) { series in
                                    if let id = series.id {
                                        NavigationLink(destination: TVDetailView(tvId: id)) {
                                            TVCellView(series: series)
                                                .onAppear {
                                                    if series == viewModel.tvSeries.last {
                                                        Task {
                                                            await viewModel.loadMore()
                                                        }
                                                    }
                                                }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                
                                if viewModel.isLoading && !viewModel.tvSeries.isEmpty {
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
            .navigationTitle("TV Series")
            .searchable(text: $viewModel.searchText, placement: .toolbar, prompt: "Search TV Series...")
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
                if viewModel.tvSeries.isEmpty {
                    Task {
                        await viewModel.fetchPopular(reset: true)
                    }
                }
            }
        }
    }
}

#Preview {
    TVDashboardView()
}
