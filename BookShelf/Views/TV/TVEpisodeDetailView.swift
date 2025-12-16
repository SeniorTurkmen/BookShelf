import SwiftUI

struct TVEpisodeDetailView: View {
    let tvId: Int
    let seasonNumber: Int
    let episodeNumber: Int
    @State private var viewModel = TVEpisodeDetailViewModel()
    @State private var selectedVideo: Video?
    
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
                        
                        // MARK: Media Gallery
                        if let stills = episode.images?.stills, !stills.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Gallery")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal)
                                    .padding(.top, 12)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    LazyHStack(spacing: 16) {
                                        ForEach(stills.prefix(10), id: \.filePath) { imageInfo in
                                            AsyncImage(url: imageInfo.url) { phase in
                                                if let image = phase.image {
                                                    image
                                                        .resizable()
                                                        .aspectRatio(contentMode: .fill)
                                                } else {
                                                    ZStack {
                                                        Rectangle().fill(.ultraThinMaterial)
                                                        ProgressView()
                                                    }
                                                }
                                            }
                                            .frame(height: 250) // 16:9 Aspect Ratio
                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                    .stroke(.white.opacity(0.1), lineWidth: 1)
                                            )
                                            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.bottom, 12)
                                }
                            }
                            .glassCard()
                        }
                        
                         // MARK: Videos Section
                        if let videos = episode.videos?.results, !videos.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Videos")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal)
                                    .padding(.top, 12)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    LazyHStack(spacing: 16) {
                                        ForEach(videos) { video in
                                            if let _ = video.embedURL {
                                                Button {
                                                    selectedVideo = video
                                                } label: {
                                                    ZStack {
                                                        AsyncImage(url: video.thumbnailURL) { phase in
                                                            if let image = phase.image {
                                                                image
                                                                    .resizable()
                                                                    .aspectRatio(contentMode: .fill)
                                                            } else {
                                                                ZStack {
                                                                    Rectangle().fill(.ultraThinMaterial)
                                                                    if let type = video.type {
                                                                        Text(type)
                                                                            .font(.caption2)
                                                                            .foregroundStyle(.white)
                                                                    }
                                                                }
                                                            }
                                                        }
                                                        .frame(width: 200, height: 113) // 16:9
                                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                                        
                                                        // Play Icon Overlay
                                                        Image(systemName: "play.circle.fill")
                                                            .font(.system(size: 40))
                                                            .foregroundStyle(.white.opacity(0.8))
                                                            .shadow(radius: 5)
                                                    }
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .stroke(.white.opacity(0.1), lineWidth: 1)
                                                    )
                                                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.bottom, 12)
                                }
                            }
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
        .sheet(item: $selectedVideo) { video in
            if let key = video.key {
                YoutubeWebView(key: key)
                    .edgesIgnoringSafeArea(.all)
                    .presentationDetents([.medium, .large])
            }
        }
    }
}


#Preview {
    TVEpisodeDetailView(tvId:1399 , seasonNumber: 1, episodeNumber: 1)
}
