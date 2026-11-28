//
//  EXIPIREXApp.swift
//  EXIPIREX
//
//  Created by KHIT SU LWIN on 2026/06/29.
//

import SwiftUI
import GoogleSignIn
import FirebaseCore


@main
struct FreshiApp: App {
   
    @State private var items: [FoodItem] = [] // items ကို ဤနေရာတွင် စတင်ကြေညာပါ
    init() {
            FirebaseApp.configure()
        }
    
    var body: some Scene {
        WindowGroup {
            MainContainerView()
        }
    }
}
