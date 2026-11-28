//
//  AuthManager.swift
//  Freshi フレッシ
//
//  Created by KHIT SU LWIN on 2026/07/03.
//

import Foundation
import FirebaseAuth
import GoogleSignIn
import Firebase
import Combine
import UIKit

@MainActor
class AuthManager: ObservableObject {
    
    static let shared = AuthManager()
    
    @Published var user: User?

    func signInWithGoogle() async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            print("Missing clientID")
            return
        }
        
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            print("No rootViewController")
            return
        }

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)
        
        guard let idToken = result.user.idToken?.tokenString else {
            print("No ID Token")
            return
        }
        
        let accessToken = result.user.accessToken.tokenString
        
        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: accessToken
        )
        
        let authResult = try await Auth.auth().signIn(with: credential)
        
        self.user = authResult.user
    }
}
