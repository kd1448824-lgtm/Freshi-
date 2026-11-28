//
//  Managers.swift
//  EXIPIREX
//
//  Created by KHIT SU LWIN on 2026/06/30.
//

import SwiftUI
import Foundation
import Combine
import UserNotifications
import FirebaseAuth     // ⚠️ အပေါ်ကအဆင့် ပြီးရင် ၎င်းလိုင်း Error ပျောက်သွားပါမည်
import GoogleSignIn

// MARK: - 1. Theme Manager (Production Version)
class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    // Explicitly private init to enforce singleton pattern cleanly
    private init() {}
    
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    @AppStorage("selectedThemeColor") var selectedThemeColor: String = "サクラピンク"
}
// MARK: - 2. Notification Manager
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var isAuthorized: Bool = false
    
    private init() {
        checkAuthorization()
    }
    
    func checkAuthorization() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            DispatchQueue.main.async {
                self.isAuthorized = success // ဒါက အဓိကပဲ
                if success {
                    print("Permission granted!")
                } else {
                    print("Permission denied!")
                }
            }
        }
    }
}
