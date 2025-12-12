import SwiftUI

struct MovieDetailView: View {
    let movieId: Int
    @State private var viewModel = MovieDetailViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            if let movie = viewModel.movieDetail {
                LiquidBackground()

                ScrollView {
                    VStack(spacing: 24) {
                        // MARK: Poster Image
                        AsyncImage(url: movie.posterURL) { image in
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
                            Text(movie.title ?? "Unknown Title")
                                .font(.system(.title, design: .rounded).bold())
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)

                            if let tagline = movie.tagline, !tagline.isEmpty {
                                Text(tagline)
                                    .font(.system(.headline, design: .rounded))
                                    .italic()
                                    .foregroundStyle(.white.opacity(0.8))
                                    .multilineTextAlignment(.center)
                            }
                        }

                        // MARK: Key Info Card (Rating, Runtime, Date, Genres)
                        VStack {
                            HStack(alignment: .center) {
                            
                                // Runtime
                                if let runtime = movie.runtime {
                                    VStack(spacing: 4) {
                                        Image(systemName: "clock")
                                            .foregroundStyle(
                                                .white.opacity(0.8)
                                            )
                                        Text("\(runtime) min")
                                            .font(.callout)
                                            .foregroundStyle(.white)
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
                                                movie.voteAverage ?? 0.0
                                            )
                                        )
                                    }
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)

                                    if let count = movie.voteCount {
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
                                if let date = movie.releaseDate {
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

                            if let genres = movie.genres, !genres.isEmpty {
                                Divider()
                                    .background(.white.opacity(0.2))
                                LazyHStack{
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
                        if let overview = movie.overview, !overview.isEmpty {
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

                        // Recommendations
                        if let recommendations = movie.recommendations?.results,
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
                                        ForEach(recommendations) { recMovie in
                                            if let id = recMovie.id {
                                                NavigationLink(
                                                    destination:
                                                        MovieDetailView(
                                                            movieId: id
                                                        )
                                                ) {
                                                    VStack {
                                                        AsyncImage(
                                                            url: recMovie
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
                                                            recMovie.title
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
        .navigationTitle("")  // Hide default title as we have a custom one
        .navigationBarTitleDisplayMode(.automatic)
        //        .safeAreaPadding() // This might double pad with ScrollView, verify visual
        .task {
            await viewModel.loadMovieDetail(id: movieId)
        }
    }
}

#Preview {
    NavigationView {
        MovieDetailView(movieId: 640146)
    }
}
