// OfferRowView.swift
// ScanSave
//
// Single merchant offer card shown in PurchaseDetailView.
// Highlights cheaper offers in green; flags more-expensive ones subtly.

import SwiftUI

struct OfferRowView: View {
    let offer: Offer
    let paidPrice: Double

    private var savings: Double {
        max(0, paidPrice - offer.effectivePrice)
    }

    private var isCheaper: Bool {
        offer.effectivePrice < paidPrice
    }

    var body: some View {
        HStack(spacing: 12) {
            // Merchant placeholder icon
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 42, height: 42)
                Image(systemName: merchantIcon(for: offer.merchantName))
                    .font(.system(size: 16))
                    .foregroundStyle(.secondary)
            }

            // Merchant name + shipping
            VStack(alignment: .leading, spacing: 3) {
                Text(offer.merchantName)
                    .font(.body.bold())

                if offer.shipping == 0 {
                    Label("Free shipping", systemImage: "shippingbox.fill")
                        .font(.caption)
                        .foregroundStyle(.savingsGreen)
                } else {
                    Text("+ \(offer.shipping, format: .currency(code: "USD")) shipping")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            // Effective price + savings delta
            VStack(alignment: .trailing, spacing: 3) {
                Text(offer.effectivePrice, format: .currency(code: "USD"))
                    .font(.body.bold())
                    .foregroundStyle(isCheaper ? .savingsGreen : .primary)

                if isCheaper && savings > 0.01 {
                    Text("Save \(savings, format: .currency(code: "USD"))")
                        .font(.caption2.bold())
                        .foregroundStyle(.savingsGreen)
                } else if !isCheaper {
                    Text("More expensive")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Same price")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isCheaper ? Color.savingsGreen.opacity(0.3) : Color.clear, lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }

    // Maps well-known merchant names to SF Symbols for visual polish.
    private func merchantIcon(for name: String) -> String {
        switch name.lowercased() {
        case let n where n.contains("amazon"): return "a.circle.fill"
        case let n where n.contains("walmart"): return "cart.fill"
        case let n where n.contains("ebay"):   return "tag.fill"
        case let n where n.contains("target"): return "scope"
        default: return "storefront.fill"
        }
    }
}

#Preview {
    VStack(spacing: 10) {
        OfferRowView(offer: Offer(merchantName: "Amazon", price: 16.99, shipping: 0.00, link: ""), paidPrice: 24.99)
        OfferRowView(offer: Offer(merchantName: "Walmart", price: 18.49, shipping: 4.99, link: ""), paidPrice: 24.99)
        OfferRowView(offer: Offer(merchantName: "eBay",    price: 14.50, shipping: 6.50, link: ""), paidPrice: 24.99)
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
