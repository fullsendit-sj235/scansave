// OfferSearchService.swift
// ScanSave
//
// Protocol-first design: the rest of the app always programs to this interface.
// Swap MockOfferSearchService → RemoteOfferSearchService at the PurchaseStore
// call-site without touching any view code.

import Foundation

/// Defines the contract for fetching online offers for a given product barcode.
protocol OfferSearchService: Sendable {
    /// Searches for available offers for the given barcode.
    /// - Parameter barcode: A UPC or EAN barcode string.
    /// - Returns: An array of `Offer` objects, sorted cheapest-first (effective price).
    /// - Throws: Any search or network error.
    func searchOffers(barcode: String) async throws -> [Offer]
}
