// BarcodeScannerView.swift
// ScanSave
//
// UIViewRepresentable wrapper around AVCaptureSession.
//
// Supported symbologies: EAN-8, EAN-13, UPC-E, Code 128, QR
//
// The Coordinator acts as AVCaptureMetadataOutputObjectsDelegate and
// holds a strong reference to the session (keeping it alive) while
// the PreviewView is on screen.  When the view is torn down,
// dismantleUIView stops the session and releases resources.

import SwiftUI
import AVFoundation

struct BarcodeScannerView: UIViewRepresentable {

    let onBarcodeFound: (String) -> Void

    // MARK: - UIViewRepresentable

    func makeCoordinator() -> Coordinator {
        Coordinator(onBarcodeFound: onBarcodeFound)
    }

    func makeUIView(context: Context) -> CameraPreviewView {
        let previewView = CameraPreviewView()
        setupSession(previewView: previewView, coordinator: context.coordinator)
        return previewView
    }

    func updateUIView(_ uiView: CameraPreviewView, context: Context) {
        // Layout updates are handled inside CameraPreviewView.layoutSubviews()
    }

    static func dismantleUIView(_ uiView: CameraPreviewView, coordinator: Coordinator) {
        coordinator.stopSession()
    }

    // MARK: - Session Setup (runs on background thread)

    private func setupSession(previewView: CameraPreviewView, coordinator: Coordinator) {
        DispatchQueue.global(qos: .userInitiated).async {
            let session = AVCaptureSession()

            guard
                let device = AVCaptureDevice.default(for: .video),
                let input  = try? AVCaptureDeviceInput(device: device),
                session.canAddInput(input)
            else { return }

            session.addInput(input)

            let output = AVCaptureMetadataOutput()
            guard session.canAddOutput(output) else { return }
            session.addOutput(output)

            // Delegate fires on main queue so UI updates are safe
            output.setMetadataObjectsDelegate(coordinator, queue: .main)
            output.metadataObjectTypes = [.ean8, .ean13, .upce, .code128, .qr]

            coordinator.session = session   // strong — keeps session alive

            DispatchQueue.main.async {
                let layer = AVCaptureVideoPreviewLayer(session: session)
                layer.videoGravity = .resizeAspectFill
                previewView.setPreviewLayer(layer)
            }

            session.startRunning()
        }
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {

        let onBarcodeFound: (String) -> Void
        var session: AVCaptureSession?  // strong — keeps session alive on heap

        // Simple debounce: ignore the same barcode within 2 seconds
        private var lastBarcode: String?
        private var lastFoundDate: Date?
        private let debounceSeconds: TimeInterval = 2.0

        init(onBarcodeFound: @escaping (String) -> Void) {
            self.onBarcodeFound = onBarcodeFound
        }

        func stopSession() {
            session?.stopRunning()
            session = nil
        }

        // MARK: - AVCaptureMetadataOutputObjectsDelegate

        func metadataOutput(
            _ output: AVCaptureMetadataOutput,
            didOutput metadataObjects: [AVMetadataObject],
            from connection: AVCaptureConnection
        ) {
            guard
                let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                let value  = object.stringValue
            else { return }

            let now = Date()
            if value == lastBarcode,
               let last = lastFoundDate,
               now.timeIntervalSince(last) < debounceSeconds {
                return  // debounce duplicate reads
            }

            lastBarcode   = value
            lastFoundDate = now
            onBarcodeFound(value)
        }
    }

    // MARK: - CameraPreviewView

    /// UIView subclass that hosts AVCaptureVideoPreviewLayer and keeps its
    /// frame in sync with the view's bounds through layoutSubviews().
    final class CameraPreviewView: UIView {

        private var previewLayer: AVCaptureVideoPreviewLayer?

        func setPreviewLayer(_ layer: AVCaptureVideoPreviewLayer) {
            previewLayer = layer
            self.layer.insertSublayer(layer, at: 0)
            layer.frame = bounds
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            previewLayer?.frame = bounds
        }
    }
}
