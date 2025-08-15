import SwiftUI
import FirebaseAuth

final class AuthViewModel: ObservableObject {
    @Published var user: FirebaseAuth.User?
    @Published var isLoading = true
    private var handle: AuthStateDidChangeListenerHandle?

    init() {
        handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.user = user
                self?.isLoading = false
            }
        }
    }
    deinit { if let h = handle { Auth.auth().removeStateDidChangeListener(h) } }
    func signOut() { try? Auth.auth().signOut() }
}

struct RootSwitcherView: View {
    @EnvironmentObject var auth: AuthViewModel

    var body: some View {
        Group {
            if auth.isLoading {
                ZStack { Brand.primary.ignoresSafeArea(); ProgressView().tint(.white) }
            } else if auth.user != nil {
                HomeView()                    // no outer NavigationStack here
            } else {
                NavigationStack { LandingView() }  // auth flow owns its stack
            }
        }
    }
}

