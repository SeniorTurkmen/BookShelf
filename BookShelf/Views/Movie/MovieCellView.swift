import SwiftUI

struct MovieCellView: View {
    let movie: Movie
    
    var body: some View {
        VStack(spacing: 8) {
            AsyncImage(url: movie.posterURL) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            ProgressView()
                                .tint(.white)
                        }
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Image(systemName: "film")
                                .font(.largeTitle)
                                .foregroundStyle(.white.opacity(0.3))
                        }
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(movie.title ?? "Unknown Title")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.white)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .padding()
        .glassCard()
        .padding()

    }
}

#Preview {
    let movie: Movie = Movie(id: 640146, title: "Ant-Man and the Wasp: Quantumania", originalTitle: "Ant-Man and the Wasp: Quantumania", overview: "Super-Hero partners Scott Lang and Hope van Dyne, along with with Hope's parents Janet van Dyne and Hank Pym, and Scott's daughter Cassie Lang, find themselves exploring the Quantum Realm, interacting with strange new creatures and embarking on an adventure that will push them beyond the limits of what they thought possible.", releaseDate: "2023-02-15", posterPath: "/ngl2FKBlU4fhbdsrtdom9LVLBXw.jpg", backdropPath: "/8YFL5QQVPy3AgrEQxNYVSgiPEbe.jpg", voteAverage: 6.5, voteCount: 1856, popularity: 9272.643, adult: false, video: false, genreIds: [28,12,878], runtime: 1, genres: [.init(id: 28, name: "Action"), .init(id: 12, name: "Adventure"), .init(id: 878, name: "Science Fiction")])
        
    ZStack {
        LinearGradient(gradient: Gradient(colors: [.blue, .purple, .pink]), startPoint: .top, endPoint: .bottom)
            .edgesIgnoringSafeArea(.all)
        MovieCellView(movie: movie).aspectRatio(1/3, contentMode: .fit)

    }
}
