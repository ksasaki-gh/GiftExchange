//
//  QRScannerView.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/06.
//

import SwiftUI
import AVFoundation
import UIKit

struct QRScannerView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    @State private var authorization = AVAuthorizationStatus.notDetermined
    @State private var cameraUnavailable = false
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
                ScrollView {
                    VStack(spacing: 18) {
                        Text("QR読み取り")
                            .font(.largeTitle)
                            .bold()
                            .foregroundStyle(AppTheme.text(colorScheme))

                        cameraContent
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                }
            }
        }
        .task(id: scenePhase) {
            guard scenePhase == .active, scannedPayload == nil else { return }
            let status = AVCaptureDevice.authorizationStatus(for: .video)
            if status == .notDetermined, AVCaptureDevice.default(for: .video) != nil {
                _ = await AVCaptureDevice.requestAccess(for: .video)
            }
            guard !Task.isCancelled else { return }
            authorization = AVCaptureDevice.authorizationStatus(for: .video)
            cameraUnavailable = AVCaptureDevice.default(for: .video) == nil
        }
        .alert("読み取りエラー", isPresented: $showingError) {
            Button("再試行") {}
        } message: {
            Text(errorMessage)
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var cameraContent: some View {
        if cameraUnavailable {
            Text("この環境ではカメラを利用できません。")
        } else {
            switch authorization {
            case .authorized:
                if scenePhase == .active && !showingError {
                    QRScannerRepresentable(
                        onScanned: handleScannedCode,
                        onUnavailable: { cameraUnavailable = true }
                    )
                    .frame(height: 420)
                    .clipShape(RoundedRectangle(cornerRadius: 28))
                }
                Text("結果QRコードをカメラにかざしてください")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText(colorScheme))
            case .denied:
                Text("QRコードの読み取りにはカメラが必要です。このアプリの設定でカメラを許可してください。")
                Button("設定を開く") {
                    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                    openURL(url)
                }
            case .restricted:
                Text("端末の制限によりカメラを利用できません。")
            case .notDetermined:
                Text("QRコードを読み取るにはカメラの利用を許可してください。")
            @unknown default:
                Text("カメラを利用できません。")
            }
        }
    }

    private func handleScannedCode(_ code: String) {
        guard !code.isEmpty else {
            showError("QRコードの内容を読み取れませんでした。")
            return
        }

        do {
            let payload = try JSONDecoder().decode(QRPayload.self, from: Data(code.utf8))
            guard payload.type == "gift_result" else {
                showError("このアプリ用のQRコードではありません。")
                return
            }
            scannedPayload = payload
        } catch {
            showError("結果QRコードの形式が正しくありません。")
        }
    }

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}
