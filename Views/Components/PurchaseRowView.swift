// PurchaseRowView.swift
// ScanSave
//
// Compact list row for a single purchase.
// Used in PurchasesView (list) and DashboardView (recent section).

import SwiftUI

struct PurchaseRowView: View {
    let purchase: Purchase

    var body: some View {
        HStack(spacing: 12) {
            // Store icon badge
            ZStack {
                Circle()
                    .fill(Color.appPrimary.opacity(0.12))
                    .frame(width: 46, height: 46)
                Image(systemName: "barcode")
                    .foregroundStyle(.appPrimary)
                    .font(.system(size: 18))
            }

            // Purchase info
            VStack(alignment: .leading, spacing: 3) {
                Text(purchase.store)
                    .font(.body.bold())
                    .lineLimit(1)

                Text(purchase.barcode)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text(purchase.date, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            // Price + savings badge
            VStack(alignment: .trailing, spacing: 4) {
                Text(purchase.paidPrice, format: .currency(code: "USD"))
                    .font(.body.bold())

                savingsBadge
            }
        }
    }

    @ViewBuilder
    private var savingsBadge: some View {
        if let savings = purchase.missedSavings {
            if savings > 0.01 {
                Text("Save \(savings, format: .currency(code: "USD"))")
                    .font(.caption2.bold())
                    .foregroundStyle(.savingsGreen)
            } else {
                // Offers fetched, user got the best deal
                Label("Best price!", systemImage: "checkmark.seal.fill")
                    .font(.caption2.bold())
                    .foregroundStyle(.savingsGreen)
            }
        } else if purchase.offers != nil {
            // Offers exist but savings not set — edge case
            EmptyView()
        } else {
            Text("Tap to analyse")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        PurchaseRowView(purchase: Purchase(
            barcode: "012345678905",
            store: "Target",
            paidPrice: 24.99,
            missedSavings: 6.50
        ))
        .padding()

        Divider()

        PurchaseRowView(purchase: Purchase(
            barcode: "012345678905",
            store: "Amazon",
            paidPrice: 16.49,
            missedSavings: 0
        ))
        .padding()
    }
}
