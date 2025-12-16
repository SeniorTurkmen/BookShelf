import SwiftUI

struct GridBookCellView: View {
    let book: Book
    
    var body: some View {
        VStack(spacing: 12) {
            // Cover Image
            AsyncImage(url: book.coverURL) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(.regularMaterial)
                        .overlay {
                            ProgressView()
                        }
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Rectangle()
                        .fill(.regularMaterial)
                        .overlay {
                            Image(systemName: "book.closed")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                        }
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 180) // Taller for grid
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 3)
            .frame(maxWidth: .infinity) // Fill the grid cell width
            
            // Book Info
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(book.authorText)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .glassCard()
    }
}

#Preview {
    ZStack {
        LinearGradient(colors: [.black, .gray], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        
        GridBookCellView(book: .init(
            id: "1",
            selfLink:  "https://books.google.com/books?id=mock",
            volumeInfo: .init(
                title: "The Great Gatsby",
                subtitle: "The American Dream Comes to Life",
                authors: ["F. Scott Fitzgerald"],
                publisher: "Scribner",
                publishedDate: "1925-04-10",
                description: "A classic novel set in the Roaring Twenties.",
                pageCount: 180,
                categories: ["Fiction"],
                imageLinks: .init(smallThumbnail: "",thumbnail: "https://books.google.com/books/content?id=mock&printsec=frontcover&img=1&zoom=1&source=gbs_api"),
                language: "en",
                previewLink: "https://books.google.com/books?id=mock"
            ),
            meta: nil
        ))
        .padding(50)
    }
}
