// Offer.swift
// ScanSave
//
// Represents a single merchant listing for a product.
// effectivePrice = price + shipping, used for all savings calculations.

import Foundation

struct Offer: Identifiable, Codable, Hashable {
    let id: UUID
    var merchantName: String
    var price: Double
    var shipping: Double

    /// Deep link to the product page.
    /// In mock mode this is a placeholder — swap with real URLs during API integration.
    var link: String

    /// The true cost to the buyer including shipping.
    /// Savings formula: max(0, paidPrice - cheapestOffer.effectivePrice)
    var effectivePrice: Double {
        price + shipping
    }

    init(
        id: UUID = UUID(),
        merchantName: String,
        price: Double,
        shipping: Double,
        link: String
    ) {
        self.id = id
        self.merchantName = merchantName
        self.price = price
        self.shipping = shipping
        self.link = link
    }
}
