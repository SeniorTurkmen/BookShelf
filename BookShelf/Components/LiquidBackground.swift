import SwiftUI

struct LiquidBackground: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            // Base layer - Dark Background
            Color.black.ignoresSafeArea()
            
            // Blob 1: Purple (Top Left)
            Circle()
                .fill(Color.purple.opacity(0.4))
                .frame(width: 350, height: 350)
                .blur(radius: 60)
                .offset(x: animate ? -50 : -100, y: animate ? -100 : -200)
            
            // Blob 2: Blue (Bottom Right)
            Circle()
                .fill(Color.blue.opacity(0.4))
                .frame(width: 350, height: 350)
                .blur(radius: 60)
                .offset(x: animate ? 50 : 100, y: animate ? 100 : 200)
            
            // Blob 3: Pink (Center)
            Circle()
                .fill(Color.pink.opacity(0.3))
                .frame(width: 300, height: 300)
                .blur(radius: 50)
                .offset(x: animate ? -20 : 20, y: animate ? 20 : -20)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                animate.toggle()
            }
        }
    }
}

#Preview {
    LiquidBackground()
}
