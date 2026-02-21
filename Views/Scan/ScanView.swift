// ScanView.swift
// ScanSave
//
// The live camera scanning screen (Tab 1).
//
// State machine:
//   notDetermined → request permission
//   authorized    → show live scanner + overlay
//   denied        → show settings prompt
//   restricted    → show settings prompt
//
// After a barcode is detected (or manually entered), AddPurchaseView
// is presented as a sheet.  On dismiss the scanner resets and resumes.

import SwiftUI
import AVFoundation

struct ScanView: View {

    @EnvironmentObject var purchaseStore: PurchaseStore
    @StateObject private var viewModel = ScanViewModel()

    @State private var manualBarcodeText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                cameraLayer
                overlayLayer
            }
            .ignoresSafeArea(edges: .bottom)
            .navigationTitle("Scan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.isShowingManualEntry = true
                    } label: {
                        Image(systemName: "keyboard")
                            .accessibilityLabel("Enter barcode manually")
                    }
                }
            }
            // AddPurchase sheet
            .sheet(isPresented: $viewModel.isShowingAddPurchase, onDismiss: {
                viewModel.reset()
            }) {
                AddPurchaseView(barcode: viewModel.scannedBarcode) { newPurchase in
                    purchaseStore.addPurchase(newPurchase)
                }
            }
            // Manual entry alert
            .alert("Enter Barcode Manually", isPresented: $viewModel.isShowingManualEntry) {
                TextField("e.g. 012345678905", text: $manualBarcodeText)
                    .keyboardType(.numberPad)
                Button("Cancel", role: .cancel) {
                    manualBarcodeText = ""
                }
                Button("Done") {
                    viewModel.handleManualEntry(manualBarcodeText)
                    manualBarcodeText = ""
                }
            } message: {
                Text("Type the barcode number from the product packaging.")
            }
            .onAppear {
                viewModel.requestCameraPermissionIfNeeded()
            }
            .onReceive(
                NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            ) { _ in
                viewModel.refreshPermissionStatus()
            }
        }
    }

    // MARK: - Layers

    @ViewBuilder
    private var cameraLayer: some View {
        switch viewModel.cameraPermission {
        case .authorized:
            BarcodeScannerView { barcode in
                viewModel.handleScannedBarcode(barcode)
            }
            .ignoresSafeArea()

        case .denied, .restricted:
            permissionDeniedView

        default:
            // .notDetermined — waiting for the system permission dialog
            Color.black.ignoresSafeArea()
        }
    }

    private var overlayLayer: some View {
        VStack {
            Spacer()
            scanFrame
            Spacer()
            hintLabel
        }
    }

    // MARK: - Overlay Components

    private var scanFrame: some View {
        ZStack {
            // Dim the area outside the frame
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .mask(
                    Rectangle()
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .frame(width: 264, height: 164)
                                .blendMode(.destinationOut)
                        )
                        .compositingGroup()
                )

            // Bright border
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.85), lineWidth: 2)
                .frame(width: 264, height: 164)

            // Corner accents in brand colour
            CornerMarkers()
                .frame(width: 264, height: 164)
        }
    }

    private var hintLabel: some View {
        Text("Point the camera at a barcode")
            .font(.subheadline)
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.black.opacity(0.55))
            .clipShape(Capsule())
            .padding(.bottom, 48)
    }

    // MARK: - Permission Denied

    private var permissionDeniedView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "camera.slash.fill")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                Text("Camera Access Required")
                    .font(.title2.bold())

                Text("ScanSave needs camera access to scan barcodes.\nYou can enable it in Settings.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.appPrimary)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .ignoresSafeArea()
    }
}

// MARK: - Corner Markers

/// Draws four L-shaped corner accents inside the scan frame.
private struct CornerMarkers: View {
    private let size: CGFloat  = 22
    private let width: CGFloat = 4

    var body: some View {
        ZStack {
            // Top-left
            corner().frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            // Top-right
            corner().rotationEffect(.degrees(90)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            // Bottom-right
            corner().rotationEffect(.degrees(180)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            // Bottom-left
            corner().rotationEffect(.degrees(270)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
    }

    private func corner() -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: size))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: size, y: 0))
        }
        .stroke(Color.appPrimary, style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}

#Preview {
    ScanView()
        .environmentObject(PurchaseStore())
}
