// RemoteOfferSearchService.swift
// ScanSave
//
// Production stub — NOT yet connected to a real API.
//
// ── Integration Guide ────────────────────────────────────────────────────────
//
//  1. Choose an API provider:
//       • SerpAPI (Google Shopping) — https://serpapi.com
//       • PriceAPI                  — https://priceapi.com
//       • Barcodelookup API         — https://www.barcodelookup.com/api
//       • BestBuy Open API          — https://developer.bestbuy.com
//
//  2. Store your API key securely — never commit it to source control.
//     Use an .xcconfig file injected via Xcode build settings:
//       OFFER_API_KEY = $(OFFER_API_KEY)   ← reads from environment / CI secret
//
//  3. Replace the TODO block below with the actual URLSession call.
//
//  4. Define a Codable struct matching the API's JSON structure and map
//     its fields to [Offer].
//
//  5. Inject this service into PurchaseStore:
//       PurchaseStore(offerService: RemoteOfferSearchService(apiKey: "your-key"))
//
// ─────────────────────────────────────────────────────────────────────────────

import Foundation

final class RemoteOfferSearchService: OfferSearchService, @unchecked Sendable {

    private let apiKey: String
    private let session: URLSession

    init(apiKey: String, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }

    func searchOffers(barcode: String) async throws -> [Offer] {
        // ── TODO: Replace this block with a real API call ──────────────────
        //
        // Example (SerpAPI Google Shopping):
        //
        //   let encoded = barcode.addingPercentEncoding(
        //       withAllowedCharacters: .urlQueryAllowed) ?? barcode
        //   guard let url = URL(string:
        //       "https://serpapi.com/search.json?engine=google_shopping" +
        //       "&q=\(encoded)&api_key=\(apiKey)") else {
        //       throw RemoteSearchError.invalidURL
        //   }
        //   let (data, response) = try await session.data(from: url)
        //   guard (response as? HTTPURLResponse)?.statusCode == 200 else {
        //       throw RemoteSearchError.httpError(
        //           (response as? HTTPURLResponse)?.statusCode ?? 0)
        //   }
        //   let parsed = try JSONDecoder().decode(SerpAPIResponse.self, from: data)
        //   return parsed.shoppingResults.prefix(3).map {
        //       Offer(merchantName: $0.source,
        //             price: $0.extractedPrice,
        //             shipping: 0,
        //             link: $0.link)
        //   }
        // ───────────────────────────────────────────────────────────────────

        throw RemoteSearchError.notImplemented
    }
}

// MARK: - Errors

enum RemoteSearchError: LocalizedError {
    case notImplemented
    case invalidURL
    case invalidAPIKey
    case httpError(Int)
    case networkError(Error)
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .notImplemented:   return "Remote search is not yet implemented. Using mock data."
        case .invalidURL:       return "Could not construct a valid API URL."
        case .invalidAPIKey:    return "Invalid or missing API key."
        case .httpError(let c): return "HTTP error \(c) from the offers API."
        case .networkError(let e): return "Network error: \(e.localizedDescription)"
        case .decodingError(let e): return "Decoding error: \(e.localizedDescription)"
        }
    }
}
