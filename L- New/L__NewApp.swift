//
//  L__NewApp.swift
//  L- New
//
//  Created by Maram on 02/05/1447 AH.
//


import SwiftUI
import SwiftData

@main
struct MyLearningAppApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(GoalManager.shared)
                .modelContainer(for: GoalModel.self)
        }
    }
}

