//
//  QRScannerRepresentable.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/05/06.
//

import SwiftUI
import AVFoundation

struct QRScannerRepresentable: UIViewControllerRepresentable {
    let onScanned: (String) -> Void
    let onUnavailable: () -> Void

    func makeUIViewController(context: Context) -> ScannerViewController {
        ScannerViewController()
    }

    func updateUIViewController(_ controller: ScannerViewController, context: Context) {
        controller.onScanned = onScanned
        controller.onUnavailable = onUnavailable
    }

    static func dismantleUIViewController(_ controller: ScannerViewController, coordinator: ()) {
        controller.endScanning()
    }
}

final class ScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onScanned: ((String) -> Void)?
    var onUnavailable: (() -> Void)?

    private let session = AVCaptureSession()
    private static let sessionQueue = DispatchQueue(label: "GiftExchange.QRScanner")
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var pendingStart: DispatchWorkItem?
    private var isVisible = false
    private var isDismantled = false
    private var awaitingRetry = false

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !isDismantled else { return }
        isVisible = true

        if previewLayer == nil && !setupCamera() {
            onUnavailable?()
            return
        }
        startScanning()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isVisible = false
        stopScanning()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    func endScanning() {
        isDismantled = true
        onScanned = nil
        onUnavailable = nil
        stopScanning()
    }

    private func startScanning() {
        guard isVisible, !isDismantled, !awaitingRetry, previewLayer != nil else { return }

        pendingStart?.cancel()
        let start = DispatchWorkItem { [session, weak self] in
            if !session.isRunning {
                session.startRunning()
            }
            if !session.isRunning {
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.isVisible, !self.isDismantled, !self.awaitingRetry else { return }
                    self.onUnavailable?()
                }
            }
        }
        pendingStart = start
        Self.sessionQueue.async(execute: start)
    }

    private func stopScanning() {
        pendingStart?.cancel()
        pendingStart = nil
        Self.sessionQueue.async { [session] in
            if session.isRunning {
                session.stopRunning()
            }
        }
    }

    private func setupCamera() -> Bool {
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else {
            return false
        }

        let output = AVCaptureMetadataOutput()
        session.beginConfiguration()
        defer { session.commitConfiguration() }

        guard session.canAddInput(input) else { return false }
        session.addInput(input)
        guard session.canAddOutput(output) else { return false }
        session.addOutput(output)
        guard output.availableMetadataObjectTypes.contains(.qr) else { return false }

        output.setMetadataObjectsDelegate(self, queue: .main)
        output.metadataObjectTypes = [.qr]

        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        previewLayer = layer
        return true
    }

    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard isVisible, !isDismantled, !awaitingRetry,
              let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              object.type == .qr else { return }

        awaitingRetry = true
        stopScanning()
        onScanned?(object.stringValue ?? "")
    }
}
