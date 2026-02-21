// PurchaseDetailView.swift
// ScanSave
//
// Detail screen for a single purchase.
//
// Displays:
//  • Summary card (barcode, store, date, price paid)
//  • Savings banner when cheaper alternatives exist
//  • Top 3 online offers (OfferRowView)
//  • "Find Cheaper Prices" / "Refresh Prices" button
//
// The @State var purchase is kept in sync with the store via onReceive so
// that loading-spinner state and freshly fetched offers reflect immediately.

import SwiftUI
import Combine

struct PurchaseDetailView: View {

    @EnvironmentObject var purchaseStore: PurchaseStore

    // Local copy — updated by onReceive when the store mutates this record
    @State var purchase: Purchase

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                summaryCard
                savingsBanner
                offersSection
                findCheaperButton
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Purchase Detail")
        .navigationBarTitleDisplayMode(.inline)
        // Sync local state when PurchaseStore updates this record
        .onReceive(purchaseStore.$purchases) { updatedList in
            if let fresh = updatedList.first(where: { $0.id == purchase.id }) {
                purchase = fresh
            }
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    label("Barcode")
                    Text(purchase.barcode)
                        .font(.system(.body, design: .monospaced).bold())
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    label("Date")
                    Text(purchase.date, style: .date)
                        .font(.body)
                }
            }

            Divider()

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    label("Store")
                    Text(purchase.store)
                        .font(.title3.bold())
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    label("You Paid")
                    Text(purchase.paidPrice, format: .currency(code: "USD"))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.appPrimary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
    }

    // MARK: - Savings Banner

    @ViewBuilder
    private var savingsBanner: some View {
        if let savings = purchase.missedSavings {
            if savings > 0.01 {
                HStack(spacing: 14) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.savingsGreen)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("You could have saved")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(savings, format: .currency(code: "USD"))
                            .font(.title2.bold())
                            .foregroundStyle(.savingsGreen)
                    }

                    Spacer()
                }
                .padding()
                .background(Color.savingsGreen.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                // savings == 0: user already got the best deal
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title2)
                        .foregroundStyle(.savingsGreen)
                    Text("You got the best available price!")
                        .font(.subheadline.bold())
                        .foregroundStyle(.savingsGreen)
                    Spacer()
                }
                .padding()
                .background(Color.savingsGreen.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    // MARK: - Offers Section

    @ViewBuilder
    private var offersSection: some View {
        if let offers = purchase.offers, !offers.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Online Offers")
                    .font(.headline)
                    .padding(.horizontal, 2)

                ForEach(offers.prefix(3)) { offer in
                    OfferRowView(offer: offer, paidPrice: purchase.paidPrice)
                }
            }
        }
    }

    // MARK: - Find Cheaper Button

    private var findCheaperButton: some View {
        Button {
            Task {
                await purchaseStore.fetchOffers(for: purchase)
            }
        } label: {
            HStack(spacing: 8) {
                if purchaseStore.isLoadingOffers {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.85)
                }
                Text(purchase.offers != nil ? "Refresh Prices" : "Find Cheaper Prices")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(purchaseStore.isLoadingOffers ? Color.appPrimary.opacity(0.7) : Color.appPrimary)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(purchaseStore.isLoadingOffers)
        .animation(.easeInOut(duration: 0.2), value: purchaseStore.isLoadingOffers)
    }

    // MARK: - Helpers

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
    }
}

#Preview {
    NavigationStack {
        PurchaseDetailView(purchase: Purchase(
            barcode: "012345678905",
            store: "Target",
            paidPrice: 24.99,
            missedSavings: 6.50,
            offers: [
                Offer(merchantName: "Amazon", price: 16.99, shipping: 0.00, link: ""),
                Offer(merchantName: "Walmart", price: 18.49, shipping: 4.99, link: ""),
                Offer(merchantName: "eBay",    price: 14.50, shipping: 6.50, link: "")
            ]
        ))
        .environmentObject(PurchaseStore())
    }
}
