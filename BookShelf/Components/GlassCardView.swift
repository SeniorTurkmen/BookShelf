import SwiftUI

struct GlassCardView<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        GlassEffectContainer {
            content
                .glassEffect(.clear, in:.rect(cornerRadius: 16, style: .continuous))
        }

    }
}

// Convenience modifier
extension View {
    func glassCard() -> some View {
        GlassCardView { self }
    }
}

#Preview {
    ZStack {
        // Background to demonstrate glass effect
        LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
        
        VStack(spacing: 20) {
            Text("Glass Card")
                .font(.title)
                .padding()
                .glassCard()
            
            VStack {
                Text("Multiline Content")
                Text("Looks great on glass")
            }
            .padding()
            .glassCard()
        }
    }
}
