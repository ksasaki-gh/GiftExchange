//
//  QRScannerView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/06.
//

import SwiftUI
import AVFoundation

struct QRScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var scannedPayload: QRPayload?
    @State private var errorMessage = ""
    @State private var showingError = false

    var body: some View {
        ZStack {
            AppTheme.background(colorScheme)
                .ignoresSafeArea()

            if let payload = scannedPayload {
                QRScannedResultView(payload: payload)
            } else {
                VStack(spacing: 18) {
                    Text("QR読み取り")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(AppTheme.text(colorScheme))

                    QRScannerRepresentable { code in
                        handleScannedCode(code)
                    }
                    .frame(height: 420)
                    .clipShape(RoundedRectangle(cornerRadius: 28))
                    .padding(.horizontal, 20)

                    Text("結果QRコードをカメラにかざしてください")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText(colorScheme))
                }
            }
        }
        .alert("読み取りエラー", isPresented: $showingError) {
            Button("OK") {}
        } message: {
            Text(errorMessage)
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func handleScannedCode(_ code: String) {
        guard let data = code.data(using: .utf8) else {
            showError("QRコードの内容を読み取れませんでした。")
            return
        }

        do {
            let payload = try JSONDecoder().decode(QRPayload.self, from: data)

            guard payload.type == "gift_result" else {
                showError("このアプリ用のQRコードではありません。")
                return
            }

            scannedPayload = payload

        } catch {
            showError("QRコードの形式が正しくありません。")
        }
    }

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}
