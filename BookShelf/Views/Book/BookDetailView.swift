import SwiftUI

struct BookDetailView: View {
    @State private var viewModel: BookDetailViewModel
    @Environment(LoaderManager.self) var loaderManager

    
    init(book: Book) {
        _viewModel = State(wrappedValue: BookDetailViewModel(book: book))
    }
    
    var body: some View {
        ZStack {
            // Blurred Background
            AsyncImage(url: viewModel.book.coverURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .blur(radius: 60)
                    .overlay(.black.opacity(0.4))
            } placeholder: {
                Color.black
            }
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Cover Image
                    AsyncImage(url: viewModel.book.coverURL) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle().fill(.ultraThinMaterial)
                    }
                    .frame(width: 200, height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
                    .padding(.top, 40)
                    
                    // Title & Author
                    VStack(spacing: 8) {
                        Text(viewModel.book.title)
                            .font(.system(.title, design: .rounded).bold())
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true) // Ensure text wraps
                        
                        Text(viewModel.book.authorText)
                            .font(.system(.title3, design: .rounded))
                            .foregroundStyle(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 24) // Added more padding
                    
                    // User Actions Container
                    VStack(spacing: 24) {
                        // Status Picker
                        Picker("Status", selection: Binding(
                            get: { viewModel.book.meta!.readingStatus},
                            set: { viewModel.updateReadingStatus($0) }
                        )) {
                            ForEach(BookUserMeta.ReadingStatus.allCases) { status in
                                Text(LocalizedStringKey(status.rawValue)).tag(status)
                            }
                        }
                        .pickerStyle(.segmented)
                        .colorMultiply(.white) // Tweak for glass look
                        
                        // Rating
                        HStack(spacing: 8) {
                            ForEach(1...5, id: \.self) { star in
                                Image(systemName: star <= viewModel.book.meta!.rating ? "star.fill" : "star")
                                    .font(.title2)
                                    .foregroundStyle(star <= viewModel.book.meta!.rating ? .yellow : .white.opacity(0.5))
                                    .onTapGesture {
                                        withAnimation {
                                            viewModel.updateRating(star)
                                        }
                                    }
                            }
                        }
                        
                        // Page Progress
                        if let totalPages = viewModel.book.volumeInfo.pageCount {
                            VStack(spacing: 8) {
                                HStack {
                                    Text("Progress")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.7))
                                    Spacer()
                                    Text("\(viewModel.book.meta!.currentPage) / \(totalPages)")
                                        .font(.caption)
                                        .foregroundStyle(.white)
                                }
                                
                                Slider(value: Binding(
                                    get: { Double(viewModel.book.meta!.currentPage) },
                                    set: { viewModel.updatePage(Int($0)) }
                                ), in: 0...Double(totalPages))
                                .tint(.white)
                            }
                        }
                    }
                    .padding(20)
                    .glassCard()
                    .padding(.horizontal, 24) // Match container padding
                    
                    // Description
                    if let description = viewModel.book.volumeInfo.description {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Description")
                                .font(.headline)
                                .foregroundStyle(.white)
                            
                            Text(description)
                                .font(.body)
                                .foregroundStyle(.white.opacity(0.8))
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(20)
                        .glassCard()
                        .padding(.horizontal, 24)
                    }
                    
                    Spacer(minLength: 50)
                }
                .frame(maxWidth: .infinity) // Prevent horizontal overflow
            }
        }
        .navigationTitle(viewModel.book.title)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaPadding()
        .task {
            Task{
                await loaderManager.perform {
                    await viewModel.loadResource()
                }
                
            }
           
        }
    }
}

#Preview {
    NavigationView {
        BookDetailView(book: Book(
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
        )).environment(LoaderManager())
    }
}
