import SwiftUI

struct GlassLoadingView: View {
    var body: some View {
        ZStack {
            // Full screen ultra-thin material background
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
                
                Text("Loading...")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(40)
            .background(.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
        }
    }
}

#Preview {
    ZStack {
        Color.blue.ignoresSafeArea()
        GlassLoadingView()
    }
}
