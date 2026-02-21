// AddPurchaseView.swift
// ScanSave
//
// Sheet presented after a barcode is scanned.
// The user confirms the price paid and the store, then taps Save.
// On save, `onSave` is called with the constructed Purchase value,
// and the sheet is dismissed — PurchaseStore picks it up from the caller.

import SwiftUI

struct AddPurchaseView: View {

    let barcode: String
    let onSave: (Purchase) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var priceText  = ""
    @State private var storeName  = ""
    @State private var showError  = false

    private let suggestedStores = ["Amazon", "Walmart", "Target", "Costco", "Best Buy", "CVS", "Walgreens"]

    var body: some View {
        NavigationStack {
            Form {
                // ── Scanned barcode ────────────────────────────────────────
                Section("Scanned Product") {
                    HStack(spacing: 10) {
                        Image(systemName: "barcode")
                            .foregroundStyle(.secondary)
                        Text(barcode)
                            .font(.system(.body, design: .monospaced))
                            .foregroundStyle(.primary)
                    }
                }

                // ── Price paid ─────────────────────────────────────────────
                Section("Price Paid") {
                    HStack {
                        Text("$")
                            .foregroundStyle(.secondary)
                            .font(.body)
                        TextField("0.00", text: $priceText)
                            .keyboardType(.decimalPad)
                    }
                }

                // ── Store ──────────────────────────────────────────────────
                Section {
                    TextField("Store name", text: $storeName)
                        .autocorrectionDisabled()

                    // Quick-fill chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(suggestedStores, id: \.self) { store in
                                Button(store) { storeName = store }
                                    .font(.caption)
                                    .buttonStyle(.bordered)
                                    .tint(storeName == store ? .appPrimary : .secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Store")
                }

                // ── Validation error ───────────────────────────────────────
                if showError {
                    Section {
                        Label("Please enter a valid price and store name.", systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Add Purchase")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { attemptSave() }
                        .fontWeight(.semibold)
                        .tint(.appPrimary)
                }
            }
        }
    }

    // MARK: - Actions

    private func attemptSave() {
        // Normalise decimal separator (some locales use comma)
        let normalised = priceText.replacingOccurrences(of: ",", with: ".")

        guard
            let price = Double(normalised),
            price > 0,
            !storeName.trimmingCharacters(in: .whitespaces).isEmpty
        else {
            withAnimation { showError = true }
            return
        }

        let purchase = Purchase(
            barcode: barcode,
            store: storeName.trimmingCharacters(in: .whitespaces),
            paidPrice: price.rounded(toDecimalPlaces: 2)
        )

        onSave(purchase)
        dismiss()
    }
}

#Preview {
    AddPurchaseView(barcode: "012345678905") { _ in }
}
