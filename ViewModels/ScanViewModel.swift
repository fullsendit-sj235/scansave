// ScanViewModel.swift
// ScanSave
//
// Manages UI state for the barcode scanning flow:
//   camera permission → live scan → AddPurchase sheet  (or manual entry alert)
//
// Kept separate from PurchaseStore so the scan screen has its own
// lightweight lifecycle (created when Scan tab appears, discarded when gone).

import Foundation
import AVFoundation

@MainActor
final class ScanViewModel: ObservableObject {

    // MARK: - Published State

    /// The last barcode value returned by the scanner or manual entry.
    @Published var scannedBarcode: String = ""

    /// Controls the AddPurchase sheet presentation.
    @Published var isShowingAddPurchase = false

    /// Controls the manual-entry alert.
    @Published var isShowingManualEntry = false

    /// Current camera authorisation status — drives cameraContent in ScanView.
    @Published var cameraPermission: AVAuthorizationStatus = .notDetermined

    // MARK: - Init

    init() {
        cameraPermission = AVCaptureDevice.authorizationStatus(for: .video)
    }

    // MARK: - Permission

    func requestCameraPermissionIfNeeded() {
        switch cameraPermission {
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor [weak self] in
                    self?.cameraPermission = granted ? .authorized : .denied
                }
            }
        default:
            break   // Already determined — nothing to do
        }
    }

    func refreshPermissionStatus() {
        cameraPermission = AVCaptureDevice.authorizationStatus(for: .video)
    }

    // MARK: - Barcode Handling

    /// Called by BarcodeScannerView when a barcode is successfully decoded.
    func handleScannedBarcode(_ barcode: String) {
        guard !barcode.isEmpty, !isShowingAddPurchase else { return }
        scannedBarcode = barcode
        isShowingAddPurchase = true
    }

    /// Called when the user submits the manual-entry alert.
    func handleManualEntry(_ barcode: String) {
        let trimmed = barcode.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        scannedBarcode = trimmed
        isShowingManualEntry = false
        isShowingAddPurchase = true
    }

    /// Resets scan state so the camera can detect the next barcode.
    func reset() {
        scannedBarcode = ""
        isShowingAddPurchase = false
    }
}
