import SwiftUI

struct TVDetailView: View {
    let tvId: Int
    @State private var viewModel = TVDetailViewModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(LoaderManager.self) var loaderManager

    var body: some View {
        ZStack {
            if let tvShow = viewModel.tvDetail {
                LiquidBackground()

                ScrollView {
                    VStack(spacing: 24) {
                        // MARK: Poster Image
                        AsyncImage(url: tvShow.posterURL) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle().fill(.ultraThinMaterial)
                        }
                        .frame(width: 200, height: 300)
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 16,
                                style: .continuous
                            )
                        )
                        .shadow(
                            color: .black.opacity(0.3),
                            radius: 20,
                            x: 0,
                            y: 10
                        )
                        .padding()
                        .glassEffect(
                            .clear,
                            in: .rect(cornerRadius: 16, style: .continuous)
                        )

                        // MARK: Title & Tagline
                        VStack {
                            Text(tvShow.name ?? "Unknown Title")
                                .font(.system(.title, design: .rounded).bold())
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)

                            if let tagline = tvShow.tagline, !tagline.isEmpty {
                                Text(tagline)
                                    .font(.system(.headline, design: .rounded))
                                    .italic()
                                    .foregroundStyle(.white.opacity(0.8))
                                    .multilineTextAlignment(.center)
                            }
                        }

                        // MARK: Key Info Card (Rating, Seasons, Date, Genres)
                        VStack {
                            
                             // User Watch Status (Added UI)
                            if let meta = tvShow.meta {
                                HStack {
                                    Picker("Status", selection: Binding(
                                        get: { meta.watchStatus },
                                        set: { viewModel.updateWatchStatus($0) }
                                    )) {
                                        ForEach(TVUserMeta.WatchStatus.allCases) { status in
                                            Text(status.rawValue).tag(status)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                }
                                .padding(.horizontal)
                                .padding(.top, 10)
                            }
                            
                            HStack(alignment: .center) {
                            
                                // Seasons/Episodes
                                VStack(spacing: 4) {
                                    Image(systemName: "tv.inset.filled")
                                        .foregroundStyle(
                                            .white.opacity(0.8)
                                        )
                                    if let seasons = tvShow.numberOfSeasons {
                                        Text("\(seasons) Seasons")
                                            .font(.caption2)
                                            .foregroundStyle(.white)
                                    }
                                    if let episodes = tvShow.numberOfEpisodes {
                                        Text("\(episodes) Eps")
                                            .font(.caption2)
                                            .foregroundStyle(.white.opacity(0.7))
                                    }
                                }

                                Divider()
                                    .frame(height: 30)
                                    .background(.white.opacity(0.3))
                                
                                // Rating
                                VStack {

                                    HStack{
                                        Image(systemName: "star.fill")
                                            .foregroundStyle(.yellow)
                                        Text(
                                            String(
                                                format: "%.1f",
                                                tvShow.voteAverage ?? 0.0
                                            )
                                        )
                                    }
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)

                                    if let count = tvShow.voteCount {
                                        Text("\(count) votes")
                                            .font(.caption2)
                                            .foregroundStyle(
                                                .white.opacity(0.6)
                                            )
                                    }
                                }

                                Divider()
                                    .frame(height: 30)
                                    .background(.white.opacity(0.3))

                                // Date
                                if let date = tvShow.firstAirDate {
                                    VStack(spacing: 4) {
                                        Image(systemName: "calendar")
                                            .foregroundStyle(
                                                .white.opacity(0.8)
                                            )
                                        Text(String(date.prefix(4)))
                                            .font(.callout)
                                            .foregroundStyle(.white)
                                    }
                                }
                            }.padding()

                            if let genres = tvShow.genres, !genres.isEmpty {
                                Divider()
                                    .background(.white.opacity(0.2))
                                HStack {
                                    ForEach(genres) { genre in
                                        if let name = genre.name {
                                            Text(name)
                                                .font(.caption)
                                                .foregroundColor(.white)
                                                .padding()
                                                .glassEffect(.clear)
                                                .multilineTextAlignment(.center)
                                        }
                                    }
                                }
                                .padding()
                            }
                        }
                        .glassCard()

                        // MARK: Overview Card
                        if let overview = tvShow.overview, !overview.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Overview")
                                    .font(.headline)
                                    .foregroundStyle(.white)

                                Text(overview)
                                    .font(.body)
                                    .foregroundStyle(.white.opacity(0.8))
                                    .lineSpacing(4)
                                    .fixedSize(
                                        horizontal: false,
                                        vertical: true
                                    )
                            }
                            .padding()
                            .glassCard()
                        }
                        
                        // MARK: Seasons Section
                        if let seasons = tvShow.seasons, !seasons.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Seasons")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal)
                                    .padding(.top)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 15) {
                                        ForEach(seasons) { season in
                                            if let poster = season.posterURL {
                                                NavigationLink(destination: TVSeasonDetailView(tvId: tvShow.id ?? 0, seasonNumber: season.seasonNumber ?? 0)) {
                                                    VStack {
                                                        AsyncImage(url: poster) { image in
                                                            image
                                                                .resizable()
                                                                .aspectRatio(contentMode: .fill)
                                                        } placeholder: {
                                                            Rectangle().fill(.ultraThinMaterial)
                                                        }
                                                        .frame(width: 100, height: 150)
                                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                                        
                                                        Text(season.name ?? "Season \(season.seasonNumber ?? 0)")
                                                            .font(.caption)
                                                            .foregroundStyle(.white)
                                                            .lineLimit(1)
                                                            .frame(width: 100)
                                                    }
                                                    .padding(8)
                                                    .glassCard()
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.bottom)
                                }
                            }
                            .glassCard()
                        }

                        // Recommendations
                        if let recommendations = tvShow.recommendations?.results,
                            !recommendations.isEmpty
                        {
                            VStack(alignment: .leading) {
                                Text("You might also like")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding()

                                ScrollView(.horizontal, showsIndicators: false)
                                {
                                    HStack(spacing: 15) {
                                        ForEach(recommendations) { recShow in
                                            if let id = recShow.id {
                                                NavigationLink(
                                                    destination:
                                                        TVDetailView(
                                                            tvId: id
                                                        )
                                                ) {
                                                    VStack {
                                                        AsyncImage(
                                                            url: recShow
                                                                .posterURL
                                                        ) { image in
                                                            image
                                                                .resizable()
                                                                .aspectRatio(
                                                                    contentMode:
                                                                        .fill
                                                                )
                                                                .frame(
                                                                    width: 100,
                                                                    height: 150
                                                                )
                                                                .clipShape(
                                                                    RoundedRectangle(
                                                                        cornerRadius:
                                                                            10
                                                                    )
                                                                )
                                                        } placeholder: {
                                                            Rectangle()
                                                                .fill(
                                                                    .gray
                                                                        .opacity(
                                                                            0.3
                                                                        )
                                                                )
                                                                .frame(
                                                                    width: 100,
                                                                    height: 150
                                                                )
                                                        }
                                                        Text(
                                                            recShow.name
                                                                ?? "Unknown"
                                                        )
                                                        .font(.caption)
                                                        .foregroundStyle(.white)
                                                        .lineLimit(1)
                                                        .frame(width: 100)
                                                    }
                                                }
                                                .buttonStyle(.plain)
                                                .padding()
                                                .glassCard()
                                            }
                                        }
                                    }
                                }
                                .padding()
                            }
                            .glassCard()
                        }
                    }
                }
                .padding()
            } else if viewModel.isLoading {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.errorMessage {
                VStack {
                    Text("Error")
                    .font(.headline)
                    .foregroundStyle(.red)
                    Text(error)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                }
            }
        }
        .navigationTitle(viewModel.tvDetail?.name ?? "Show Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            Task {
                await loaderManager.perform {
                    await viewModel.loadTVDetail(id: tvId)
                }
            }
        }
    }
}


#Preview {
    TVDetailView(tvId: 1399,)
}
