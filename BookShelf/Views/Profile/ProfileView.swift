import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @Environment(AuthManager.self) var authManager
    @Environment(LoaderManager.self) var loaderManager
    
    var body: some View {
        NavigationStack {
            ZStack {
                LiquidBackground()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Header removed in favor of navigationTitle
                        
                        // User Info Card
                    VStack(spacing: 20) {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundStyle(.white.opacity(0.8))
                            .shadow(color: .white.opacity(0.3), radius: 10)
                        
                        VStack(spacing: 8) {
                            Text(authManager.userSession?.email ?? "Guest User")
                                .font(.headline)
                                .foregroundStyle(.white)
                            
                            if let uid = authManager.userSession?.uid {
                                Text("ID: \(uid.prefix(6))...")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.6))
                            }
                        }
                    }
                    .padding(30)
                    .glassCard()
                    
                    // App Info Card
                    VStack(spacing: 16) {
                        HStack {
                            Text("App Version")
                                .foregroundStyle(.white)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        
                        Divider().background(.white.opacity(0.2))
                        
                        HStack {
                            Text("Build")
                                .foregroundStyle(.white)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                    .padding(20)
                    .glassCard()
                    
                    Spacer(minLength: 20)
                    
                    // Logout Button
                    Button(role: .destructive) {
                        Task {
                            authManager.signOut()
                        }
                    } label: {
                        Text("Sign Out")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
                    .tint(.red.opacity(0.7))
                    .padding(.horizontal)
                }
                .padding(.horizontal)
                .padding(.bottom, 100) // Space for Tab Bar
            }
        }
        .navigationTitle("Profile")
        }
    }
}

#Preview {
    ProfileView()
        .environment(AuthManager())
        .environment(LoaderManager())
}
