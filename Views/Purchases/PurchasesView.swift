// PurchasesView.swift
// ScanSave
//
// Tab 2 — scrollable list of all recorded purchases.
// Supports swipe-to-delete, empty state, and navigation to detail.

import SwiftUI

struct PurchasesView: View {

    @EnvironmentObject var purchaseStore: PurchaseStore

    var body: some View {
        NavigationStack {
            Group {
                if purchaseStore.purchases.isEmpty {
                    emptyState
                } else {
                    purchaseList
                }
            }
            .navigationTitle("Purchases")
            .background(Color(.systemGroupedBackground))
        }
    }

    // MARK: - Purchase List

    private var purchaseList: some View {
        List {
            ForEach(purchaseStore.purchases) { purchase in
                NavigationLink(destination: PurchaseDetailView(purchase: purchase)) {
                    PurchaseRowView(purchase: purchase)
                }
                // Remove default list row chrome so cards float cleanly
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowSeparator(.hidden)
            }
            .onDelete(perform: purchaseStore.deletePurchases)
        }
        .listStyle(.plain)
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer()

            Image(systemName: "bag")
                .font(.system(size: 68))
                .foregroundStyle(.quaternary)

            VStack(spacing: 6) {
                Text("No Purchases Yet")
                    .font(.title2.bold())

                Text("Scan a product barcode to start\ntracking your spending and savings.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    PurchasesView()
        .environmentObject(PurchaseStore())
}
