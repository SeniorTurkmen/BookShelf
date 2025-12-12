import SwiftUI

struct TVEpisodeDetailView: View {
    let tvId: Int
    let seasonNumber: Int
    let episodeNumber: Int
    @State private var viewModel = TVEpisodeDetailViewModel()
    
    var body: some View {
        ZStack {
            LiquidBackground()
            
            ScrollView {
                if let episode = viewModel.episodeDetail {
                    VStack(alignment: .leading, spacing: 24) {
                        // Still Image
                        AsyncImage(url: episode.stillURL) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle().fill(.ultraThinMaterial)
                        }
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(radius: 10)
                        .glassCard()
                        
                        // Title & Info
                        VStack(alignment: .leading, spacing: 8) {
                            Text(episode.name ?? "Episode \(episode.episodeNumber ?? episodeNumber)")
                                .font(.title.bold())
                                .foregroundStyle(.white)
                            
                            HStack {
                                if let airDate = episode.airDate {
                                    Label(airDate, systemImage: "calendar")
                                }
                                Spacer()
                                if let runtime = episode.runtime {
                                    Label("\(runtime) min", systemImage: "clock")
                                }
                                Spacer()
                                if let vote = episode.voteAverage {
                                    Label(String(format: "%.1f", vote), systemImage: "star.fill")
                                        .foregroundStyle(.yellow)
                                }
                            }
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                        }
                        .padding()
                        .glassCard()
                        
                        // Overview
                        if let overview = episode.overview, !overview.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Overview")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Text(overview)
                                    .font(.body)
                                    .foregroundStyle(.white.opacity(0.8))
                                    .lineSpacing(4)
                            }
                            .padding()
                            .glassCard()
                        }
                        
                        // Guest Stars
                        if let guestStars = episode.guestStars, !guestStars.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Guest Stars")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(guestStars) { star in
                                            VStack {
                                                AsyncImage(url: star.profileURL) { image in
                                                    image
                                                        .resizable()
                                                        .aspectRatio(contentMode: .fill)
                                                } placeholder: {
                                                    Circle().fill(.white.opacity(0.1))
                                                }
                                                .frame(width: 80, height: 80)
                                                .clipShape(Circle())
                                                
                                                Text(star.name ?? "")
                                                    .font(.caption)
                                                    .foregroundStyle(.white)
                                                    .lineLimit(1)
                                                    .frame(width: 80)
                                                
                                                Text(star.character ?? "")
                                                    .font(.caption2)
                                                    .foregroundStyle(.white.opacity(0.6))
                                                    .lineLimit(1)
                                                    .frame(width: 80)
                                            }
                                        }
                                    }
                                }
                            }
                            .padding()
                            .glassCard()
                        }
                        
                        // Crew
                        if let crew = episode.crew, !crew.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Crew")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(crew) { member in
                                            VStack {
                                                AsyncImage(url: member.profileURL) { image in
                                                    image
                                                        .resizable()
                                                        .aspectRatio(contentMode: .fill)
                                                } placeholder: {
                                                    Circle().fill(.white.opacity(0.1))
                                                }
                                                .frame(width: 80, height: 80)
                                                .clipShape(Circle())
                                                
                                                Text(member.name ?? "")
                                                    .font(.caption)
                                                    .foregroundStyle(.white)
                                                    .lineLimit(1)
                                                    .frame(width: 80)
                                                
                                                Text(member.job ?? "")
                                                    .font(.caption2)
                                                    .foregroundStyle(.white.opacity(0.6))
                                                    .lineLimit(1)
                                                    .frame(width: 80)
                                            }
                                        }
                                    }
                                }
                            }
                            .padding()
                            .glassCard()
                        }
                        
                        Spacer(minLength: 50)
                    }
                    .padding()
                } else if viewModel.isLoading {
                     ProgressView()
                        .tint(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
        }
        .safeAreaPadding()
        .navigationTitle(viewModel.episodeDetail?.name ?? "Episode Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadEpisodeDetail(tvId: tvId, seasonNumber: seasonNumber, episodeNumber: episodeNumber)
        }
    }
}


#Preview {
    TVEpisodeDetailView(tvId:1399 , seasonNumber: 1, episodeNumber: 1)
}
