// ScanSaveApp.swift
// ScanSave
//
// App entry point.
//
// PurchaseStore is created once here and propagated via environmentObject
// so every view in the hierarchy can access it without prop-drilling.
//
// ── Xcode project setup checklist ────────────────────────────────────────────
//  1. Set minimum deployment target → iOS 16 (required for Swift Charts).
//  2. Add NSCameraUsageDescription to Info.plist:
//       Key:   Privacy - Camera Usage Description
//       Value: "ScanSave uses the camera to scan product barcodes."
//  3. To use RemoteOfferSearchService, pass it into PurchaseStore here:
//       PurchaseStore(offerService: RemoteOfferSearchService(apiKey: "YOUR_KEY"))
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

@main
struct ScanSaveApp: App {

    @StateObject private var purchaseStore = PurchaseStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(purchaseStore)
        }
    }
}
