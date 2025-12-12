import Foundation
import FirebaseAuth
import Observation

@Observable
class AuthManager {
    var userSession: User?
    var errorMessage: String = ""
    private var handle: AuthStateDidChangeListenerHandle?
    
    init() {
        // Start listening to auth changes
        handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.userSession = user
        }
    }
    
    deinit {
        if let handle = handle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
    
    func signIn(email: String, password: String) async {
        errorMessage = ""
        do {
            let _ = try await Auth.auth().signIn(withEmail: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func signUp(email: String, password: String) async {
        errorMessage = ""
        do {
            let _ = try await Auth.auth().createUser(withEmail: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func goWithAnonymous() async {
        errorMessage = ""
        do {
            let _ = try await Auth.auth().signInAnonymously()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func signOut() {
        errorMessage = ""
        do {
            try Auth.auth().signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
