// MockOfferSearchService.swift
// ScanSave
//
// Default implementation for development & demo runs.
// Returns deterministic mock offers derived from the barcode characters,
// so the same barcode always produces the same prices — useful for UI testing.

import Foundation

final class MockOfferSearchService: OfferSearchService {

    func searchOffers(barcode: String) async throws -> [Offer] {
        // Simulate realistic network latency (0.8 – 1.4 s)
        let delay = UInt64.random(in: 800_000_000...1_400_000_000)
        try await Task.sleep(nanoseconds: delay)

        // Deterministic base price from barcode — same input, same output.
        // Using unicode scalar sum (overflow-safe, not session-randomised like hashValue).
        let scalarSum = barcode.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        let basePrice = (Double(abs(scalarSum) % 40) + 15.0).rounded(toDecimalPlaces: 2)

        let offers: [Offer] = [
            Offer(
                merchantName: "Amazon",
                price: (basePrice * 0.88).rounded(toDecimalPlaces: 2),
                shipping: 0.00,         // Prime-style free shipping
                link: "https://www.amazon.com"   // placeholder — swap during API integration
            ),
            Offer(
                merchantName: "Walmart",
                price: (basePrice * 0.93).rounded(toDecimalPlaces: 2),
                shipping: 4.99,
                link: "https://www.walmart.com"
            ),
            Offer(
                merchantName: "eBay",
                price: (basePrice * 0.80).rounded(toDecimalPlaces: 2),
                shipping: 6.50,
                link: "https://www.ebay.com"
            )
        ]

        // Return cheapest effective price first
        return offers.sorted { $0.effectivePrice < $1.effectivePrice }
    }
}
