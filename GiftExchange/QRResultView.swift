//
//  QRResultView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/06.
//

import SwiftUI

struct QRResultView: View {
    @Environment(\.colorScheme) private var colorScheme

    let result: DrawResult
    let groupName: String
    let eventDate: Date

    var body: some View {
        VStack(spacing: 24) {

            Text("QRコード")
                .font(.largeTitle)
                .bold()

            if let image = qrImage {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 260, height: 260)
                    .padding()
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
            }

            Text("このQRを読み取ると結果が表示されます")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(AppTheme.background(colorScheme))
        .navigationTitle("QR表示")
    }

    private var qrImage: UIImage? {
        let json = makeJSON()
        return QRGenerator.generate(from: json)
    }

    private func makeJSON() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let dict: [String: String] = [
            "type": "gift_result",
            "groupName": groupName,
            "eventDate": formatter.string(from: eventDate),
            "receiverName": result.receiverName,
            "giverName": result.giverName,
            "giftGenre": result.giftGenre
        ]

        if let data = try? JSONSerialization.data(withJSONObject: dict),
           let string = String(data: data, encoding: .utf8) {
            return string
        }

        return ""
    }
}
