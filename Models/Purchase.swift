// Purchase.swift
// ScanSave
//
// Architecture: Value-type model kept Codable for JSON persistence.
// missedSavings and offers are optional — nil until the user requests
// an offer search for that particular purchase.

import Foundation

struct Purchase: Identifiable, Codable, Hashable {
    let id: UUID
    var barcode: String
    var store: String
    var paidPrice: Double
    var date: Date

    /// Difference between what the user paid and the cheapest online effective price.
    /// nil = offers have never been fetched yet.
    /// 0   = user already got the best deal.
    var missedSavings: Double?

    /// Top online offers returned by the OfferSearchService.
    var offers: [Offer]?

    init(
        id: UUID = UUID(),
        barcode: String,
        store: String,
        paidPrice: Double,
        date: Date = Date(),
        missedSavings: Double? = nil,
        offers: [Offer]? = nil
    ) {
        self.id = id
        self.barcode = barcode
        self.store = store
        self.paidPrice = paidPrice
        self.date = date
        self.missedSavings = missedSavings
        self.offers = offers
    }
}
