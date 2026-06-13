//
//  QRPayload.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/06.
//

import Foundation

struct QRPayload: Codable, Identifiable {
    var id = UUID()

    let type: String
    let groupName: String
    let eventDate: String
    let receiverName: String
    let giverName: String
    let giftGenre: String

    enum CodingKeys: String, CodingKey {
        case type
        case groupName
        case eventDate
        case receiverName
        case giverName
        case giftGenre
    }
}
