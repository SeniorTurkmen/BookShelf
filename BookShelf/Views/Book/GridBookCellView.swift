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
        
        GridBookCellView(book: Book(
            id: "1",
            volumeInfo: .init(
                title: "The Design of Everyday Things",
                authors: ["Don Norman"],
                description: "Design book",
                pageCount: 300,
                imageLinks: .init(thumbnail: "https://books.google.com/books/content?id=mock&printsec=frontcover&img=1&zoom=1&source=gbs_api")
            )
        ))
        .padding(50)
    }
}
