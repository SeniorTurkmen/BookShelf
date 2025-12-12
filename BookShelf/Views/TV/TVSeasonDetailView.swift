import SwiftUI

struct TVSeasonDetailView: View {
    let tvId: Int
    let seasonNumber: Int
    @State private var viewModel = TVSeasonDetailViewModel()
    
    var body: some View {
        ZStack {
            LiquidBackground()
            
            ScrollView {
                if let season = viewModel.seasonDetail {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        HStack(alignment: .top, spacing: 16) {
                            AsyncImage(url: season.posterURL) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Rectangle().fill(.ultraThinMaterial)
                            }
                            .frame(width: 120, height: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(radius: 10)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text(season.name ?? "Season \(season.seasonNumber ?? seasonNumber)")
                                    .font(.title2.bold())
                                    .foregroundStyle(.white)
                                
                                if let airDate = season.airDate {
                                    Text("Aired: \(airDate)")
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.7))
                                }
                                
                                if let overview = season.overview, !overview.isEmpty {
                                    Text(overview)
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.8))
                                        .lineLimit(4)
                                }
                            }
                        }
                        .padding()
                        .glassCard()
                        
                        // Episodes List
                        if let episodes = season.episodes, !episodes.isEmpty {
                            Text("Episodes")
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal)
                            
                            LazyVStack(spacing: 16) {
                                ForEach(episodes) { episode in
                                    NavigationLink(destination: TVEpisodeDetailView(tvId: tvId, seasonNumber: season.seasonNumber ?? seasonNumber, episodeNumber: episode.episodeNumber ?? 0)) {
                                        EpisodeCellView(episode: episode)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        Spacer(minLength: 50)
                    }
                    .padding(.top)
                } else if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.top, 100)
                } else if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .padding()
                }
            }
        }
        .navigationTitle(viewModel.seasonDetail?.name ?? "Season Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadSeasonDetail(tvId: tvId, seasonNumber: seasonNumber)
        }
    }
}

struct EpisodeCellView: View {
    let episode: Episode
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Still Image
            AsyncImage(url: episode.stillURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle().fill(.white.opacity(0.1))
                    .overlay {
                        Image(systemName: "tv")
                            .foregroundStyle(.white.opacity(0.3))
                    }
            }
            .frame(width: 120, height: 68)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("\(episode.episodeNumber ?? 0). \(episode.name ?? "Untitled")")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if let runtime = episode.runtime {
                        Text("\(runtime)m")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                
                if let overview = episode.overview, !overview.isEmpty {
                    Text(overview)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(2)
                }
                
                if let airDate = episode.airDate {
                   Text(airDate)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                }
            }
        }
        .padding(12)
        .glassCard()
    }
}

#Preview {
    TVSeasonDetailView(tvId: 1399, seasonNumber: 1)
}
