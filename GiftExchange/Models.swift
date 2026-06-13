//
//  Models.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import Foundation
import SwiftData

@Model
final class GiftGroup {
    var name: String
    var eventDate: Date
    var budget: Int
    var createdAt: Date
    var participants: [Participant]
    var results: [DrawResult]

    init(
        name: String,
        eventDate: Date,
        budget: Int,
        participants: [Participant] = [],
        results: [DrawResult] = []
    ) {
        self.name = name
        self.eventDate = eventDate
        self.budget = budget
        self.createdAt = Date()
        self.participants = participants
        self.results = results
    }
}

@Model
final class Participant {
    var name: String
    var broughtGenre: String
    var wantedGenre: String
    var ngGenre: String

    init(
        name: String,
        broughtGenre: String = "",
        wantedGenre: String = "",
        ngGenre: String = ""
    ) {
        self.name = name
        self.broughtGenre = broughtGenre
        self.wantedGenre = wantedGenre
        self.ngGenre = ngGenre
    }
}

@Model
final class DrawResult {
    var receiverName: String
    var giverName: String
    var giftGenre: String

    init(receiverName: String, giverName: String, giftGenre: String) {
        self.receiverName = receiverName
        self.giverName = giverName
        self.giftGenre = giftGenre
    }
}
