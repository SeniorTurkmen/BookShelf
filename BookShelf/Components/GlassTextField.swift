import SwiftUI

struct GlassTextField: View {
    @Binding var text: String
    let placeholder: String
    let icon: String
    var isSecure: Bool = false
    @State private var isVisible: Bool = false
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 24)
                .colorInvert()
            
            Group {
                if isSecure && !isVisible {
                    SecureField("", text: $text)
                } else {
                    TextField("", text: $text)
                }
            }
            .placeholder(when: text.isEmpty) {
                Text(placeholder)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .foregroundStyle(.white)
            
            if isSecure {
                Button {
                    isVisible.toggle()
                } label: {
                    Image(systemName: isVisible ? "eye.slash" : "eye")
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
        }
        .padding()
        .glassEffect(.clear, in: .rect(
            cornerRadius: 16, style: .continuous
        ))

    }
}

// Extension to support custom placeholder color
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    ZStack {
        Color.blue.ignoresSafeArea()
        VStack {
            GlassTextField(text: .constant(""), placeholder: "Email", icon: "envelope")
            GlassTextField(text: .constant("password"), placeholder: "Password", icon: "lock", isSecure: true)
        }
        .padding()
    }
}
