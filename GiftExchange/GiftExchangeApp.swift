//
//  GiftExchangeApp.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import SwiftUI
import SwiftData

@main
struct GiftExchangeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: GiftGroup.self)
    }
}
