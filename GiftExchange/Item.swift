//
//  Item.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
