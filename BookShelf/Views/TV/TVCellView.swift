import SwiftUI

struct TVCellView: View {
    let series: TVSeries
    
    var body: some View {
        VStack(spacing: 8) {
            AsyncImage(url: series.posterURL) { phase in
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
                            Image(systemName: "tv")
                                .font(.largeTitle)
                                .foregroundStyle(.white.opacity(0.3))
                        }
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(series.name ?? "Unknown Title")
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
