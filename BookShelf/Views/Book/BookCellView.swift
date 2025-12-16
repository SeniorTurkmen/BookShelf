import SwiftUI

struct BookCellView: View {
    let book: Book
    
    var body: some View {
        HStack(spacing: 16) {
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
            .frame(width: 80, height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            
            // Book Info
            VStack(alignment: .leading, spacing: 6) {
                Text(book.title)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                
                Text(book.authorText)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
        }
        .padding(12)
        .glassCard()
    }
}

#Preview {
    ZStack {
        // Preview Background
        LinearGradient(colors: [.indigo, .cyan], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        
        let sampleBook:Book = .init(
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
                previewLink: "https://books.google.com/books?id=mock",
            ),
            meta: nil
        )
        
        BookCellView(book: sampleBook)
            .padding()
    }
}
