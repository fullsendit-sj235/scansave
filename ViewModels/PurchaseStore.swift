// PurchaseStore.swift
// ScanSave
//
// Single source of truth for all purchase data.
//
// Architecture notes:
//  • @MainActor ensures every @Published mutation happens on the main thread,
//    so SwiftUI always receives updates safely.
//  • The OfferSearchService dependency is injected — swap Mock → Remote by
//    changing one line in ScanSaveApp without touching any view.
//  • Autosave on every mutation keeps data safe without explicit user action.

import Foundation
import Combine

@MainActor
final class PurchaseStore: ObservableObject {

    // MARK: - Published State

    @Published private(set) var purchases: [Purchase] = []

    /// True while an offer-search network call is in flight.
    @Published private(set) var isLoadingOffers = false

    // MARK: - Dependencies

    private let persistence: PersistenceService
    private let offerService: OfferSearchService

    // MARK: - Init

    /// - Parameters:
    ///   - offerService: Defaults to `MockOfferSearchService` for development.
    ///     Pass `RemoteOfferSearchService(apiKey:)` for production.
    ///   - persistence: Defaults to the shared singleton.
    init(
        offerService: OfferSearchService = MockOfferSearchService(),
        persistence: PersistenceService = .shared
    ) {
        self.offerService = offerService
        self.persistence = persistence
        loadPurchases()
    }

    // MARK: - CRUD

    func addPurchase(_ purchase: Purchase) {
        purchases.insert(purchase, at: 0)   // newest first
        autosave()
    }

    func deletePurchases(at offsets: IndexSet) {
        purchases.remove(atOffsets: offsets)
        autosave()
    }

    func updatePurchase(_ purchase: Purchase) {
        guard let index = purchases.firstIndex(where: { $0.id == purchase.id }) else { return }
        purchases[index] = purchase
        autosave()
    }

    // MARK: - Offer Fetching

    /// Fetches online offers for `purchase`, calculates missedSavings, then
    /// persists the updated record.  Call this from a `Task { }` in your view.
    func fetchOffers(for purchase: Purchase) async {
        isLoadingOffers = true
        defer { isLoadingOffers = false }

        do {
            let offers = try await offerService.searchOffers(barcode: purchase.barcode)

            var updated = purchase
            updated.offers = offers

            // Savings = how much cheaper the best online price is vs. what was paid.
            // Zero when the user already got the best deal.
            if let cheapest = offers.min(by: { $0.effectivePrice < $1.effectivePrice }) {
                updated.missedSavings = max(0, purchase.paidPrice - cheapest.effectivePrice)
                    .rounded(toDecimalPlaces: 2)
            }

            updatePurchase(updated)
        } catch {
            print("[PurchaseStore] Offer fetch failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Computed Stats

    var totalLifetimeSpent: Double {
        purchases.reduce(0) { $0 + $1.paidPrice }
    }

    var totalThisMonth: Double {
        let calendar = Calendar.current
        return purchases
            .filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .month) }
            .reduce(0) { $0 + $1.paidPrice }
    }

    var totalMissedSavings: Double {
        purchases.compactMap { $0.missedSavings }.reduce(0, +)
    }

    var analyzedPurchasesCount: Int {
        purchases.filter { $0.offers != nil }.count
    }

    // MARK: - Persistence

    private func loadPurchases() {
        do {
            purchases = try persistence.load()
        } catch {
            print("[PurchaseStore] Load failed: \(error.localizedDescription)")
            purchases = []
        }
    }

    private func autosave() {
        do {
            try persistence.save(purchases)
        } catch {
            print("[PurchaseStore] Save failed: \(error.localizedDescription)")
        }
    }
}
