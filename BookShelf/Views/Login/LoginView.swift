import SwiftUI

struct LoginView: View {
    @Environment(AuthManager.self) var authManager
    @Environment(LoaderManager.self) var loaderManager
    
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false // false = Login, true = Register
    
    init() {
        // Customize Segmented Control to match Liquid Glass theme
        let appearance = UISegmentedControl.appearance()
        appearance.selectedSegmentTintColor = .white
        appearance.setTitleTextAttributes([.foregroundColor: UIColor.black], for: .selected)
        appearance.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
        appearance.backgroundColor = .white.withAlphaComponent(0.1)
    }
    
    var body: some View {
        ZStack {
            LiquidBackground()
            
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 60)
                    
                    // Header Icon
                    Image(systemName: "bookmark.circle.fill") // Using bookmark to match 'collections_bookmark' roughly
                        .font(.system(size: 60))
                        .foregroundStyle(.white)
                        .shadow(color: .white.opacity(0.5), radius: 10)
                    
                    // Title & Subtitle
                    VStack(spacing: 8) {
                        Text("Welcome Back")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        
                        Text("Sign in to your account")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .padding(.bottom, 10)
                    
                    // Toggle (Login / Register)
                    Picker("Login", selection: $isSignUp){
                        Text("Login").tag(false)
                        Text("Register").tag(true)
                        
                    }
                    .pickerStyle(.segmented)
                    .glassEffect(.identity, in: .capsule )
                    .padding()

                    
                    // Form
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.headline)
                                .foregroundStyle(.white)
                            
                            GlassTextField(text: $email, placeholder: "you@example.com", icon: "envelope")
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.headline)
                                .foregroundStyle(.white)
                            
                            GlassTextField(text: $password, placeholder: "Enter your password", icon: "lock", isSecure: true)
                        }
                        
                        HStack {
                            Spacer()
                            Button("Forgot Password?") {
                                // Action
                            }
                            .font(.subheadline)
                            .foregroundStyle(.white)
                            .buttonStyle(.glass)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Error Message
                    if !authManager.errorMessage.isEmpty {
                        Text(authManager.errorMessage)
                            .font(.caption)
                            .foregroundStyle(.red.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .background(Color.black.opacity(0.3).clipShape(Capsule()).padding(-4))
                    }
                    
                    // Login/Register Button
                    Button {
                        Task {
                            await loaderManager.perform {
                                if isSignUp {
                                    await authManager.signUp(email: email, password: password)
                                } else {
                                    await authManager.signIn(email: email, password: password)
                                }
                            }
                        }
                    } label: {
                        Text(isSignUp ? "Register" : "Login")
                            .frame(maxWidth: .infinity)
                    }
                    .controlSize(.large)
                    .tint(Color.blue) // Or keep gradient if really needed, but use tint for "System" feel
                    .padding(.horizontal)
                    .buttonStyle(.glassProminent)
                    
                    // Divider
                    HStack {
                        Rectangle().fill(.white.opacity(0.2)).frame(height: 1)
                        Text("OR").font(.caption).foregroundStyle(.white.opacity(0.5))
                        Rectangle().fill(.white.opacity(0.2)).frame(height: 1)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    
                    // Social Buttons
                    VStack(spacing: 12) {
                        Button {
                            // Apple Auth Action
                        } label: {
                            Label("Continue with Apple", systemImage: "apple.logo")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                        .tint(.white)
                        .foregroundStyle(.black)
                        
                        Button {
                            Task {
                                await loaderManager.perform {
                                    await authManager.goWithAnonymous()
                                }
                            }
                        } label: {
                            Label("Continue as Guest", systemImage: "globe")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.large)
                        .tint(.white)
                    }
                    .padding(.horizontal)
                    
                    // Footer
                    VStack(spacing: 4) {
                        Text("By continuing, you agree to our")
                        HStack(spacing: 4) {
                            Text("Terms of Service").underline()
                            Text("and")
                            Text("Privacy Policy").underline()
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .scrollDismissesKeyboard(.immediately)
        }
    }
}

#Preview {
    LoginView()
        .environment(AuthManager())
        .environment(LoaderManager())
}
