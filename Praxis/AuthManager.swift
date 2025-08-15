//
//  AuthManager.swift
//  Praxis
//
//  Created by Noah Wilson on 8/15/25.
//

// AuthManager.swift
import Foundation
import FirebaseAuth
import GoogleSignIn
import UIKit

enum AuthError: Error { case invalidRootController, missingGoogleIDToken }

final class AuthManager {
    static let shared = AuthManager()
    private init() {}

    // Email/Password
    func signUp(email: String, password: String) async throws -> AuthDataResult {
        try await Auth.auth().createUser(withEmail: email, password: password)
    }

    func signIn(email: String, password: String) async throws -> AuthDataResult {
        try await Auth.auth().signIn(withEmail: email, password: password)
    }

    // Google (works for both "sign up" and "log in")
    func signInWithGoogle() async throws -> AuthDataResult {
        guard let presentingVC = Self.topViewController() else { throw AuthError.invalidRootController }

        // Present Google sign in
        let gidResult = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingVC)
        guard let idToken = gidResult.user.idToken?.tokenString else { throw AuthError.missingGoogleIDToken }
        let accessToken = gidResult.user.accessToken.tokenString

        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
        return try await Auth.auth().signIn(with: credential)
    }

    // Utility to find the top-most VC to present Google’s UI
    private static func topViewController(base: UIViewController? = {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?.rootViewController
    }()) -> UIViewController? {
        if let nav = base as? UINavigationController { return topViewController(base: nav.visibleViewController) }
        if let tab = base as? UITabBarController { return topViewController(base: tab.selectedViewController) }
        if let presented = base?.presentedViewController { return topViewController(base: presented) }
        return base
    }
}
