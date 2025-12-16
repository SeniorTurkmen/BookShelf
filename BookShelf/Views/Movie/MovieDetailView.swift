import SwiftUI

struct MovieDetailView: View {
    let movieId: Int
    @State private var viewModel = MovieDetailViewModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(LoaderManager.self) var loaderManager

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
                            
                            // User Rating / Watch Status (Added UI)
                            if let meta = movie.meta {
                                HStack {
                                    Picker("Status", selection: Binding(
                                        get: { meta.watchStatus },
                                        set: { viewModel.updateWatchStatus($0) }
                                    )) {
                                        ForEach(MovieUserMeta.WatchStatus.allCases) { status in
                                            Text(status.rawValue).tag(status)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                }
                                .padding(.horizontal)
                                .padding(.top, 10)
                            }
                            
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
        .navigationTitle(viewModel.movieDetail?.title ?? "")  // Hide default title as we have a custom one
        .navigationBarTitleDisplayMode(.automatic)
        //        .safeAreaPadding() // This might double pad with ScrollView, verify visual
        .task {
            Task {
                await viewModel.loadMovieDetail(id: movieId)
                // loadResource is called inside loadMovieDetail, but we might want to wrap in loaderManager if we separate them.
                // However, viewModel.loadMovieDetail calls loadResource internally now?
                // Let's check ViewModel.
                // In MovieDetailViewModel I added `await loadResource()` inside `loadMovieDetail`.
                // But the user's Book pattern was `await loaderManager.perform { await viewModel.loadResource() }`.
                // In BookDetailViewModel, the user separates `loadResource`.
                // But `BookDetailView` init takes a `Book`. `MovieDetailView` takes an `ID`.
                // `MovieDetailView` must fetch the Movie first (API) then Remote.
                // So my ViewModel `loadMovieDetail` handles both.
                // If I want to use LoaderManager, I should wrap the whole call?
                // `loaderManager.perform` likely handles UI loading state.
                // I will wrap the ViewModel call.
                await loaderManager.perform {
                     await viewModel.loadMovieDetail(id: movieId)
                }
            }
        }
    }
}

#Preview {
    NavigationView {
        MovieDetailView(movieId: 640146)
    }
}
