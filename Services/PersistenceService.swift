// PersistenceService.swift
// ScanSave
//
// Stores purchases as a JSON file in the app's Documents directory.
//
// Design choices:
//  • Documents directory — survives app updates, included in iCloud backups.
//  • Atomic write (.atomicWrite) — prevents corrupt files on crash mid-write.
//  • ISO 8601 dates — human-readable in the JSON, interoperable with web APIs.
//  • Singleton — one shared instance, injected into PurchaseStore.

import Foundation

final class PersistenceService {

    static let shared = PersistenceService()

    private let fileName = "purchases.json"

    private lazy var encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()

    private lazy var decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private var fileURL: URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
    }

    private init() {}

    // MARK: - Public API

    /// Encodes and atomically writes all purchases to disk.
    func save(_ purchases: [Purchase]) throws {
        let data = try encoder.encode(purchases)
        try data.write(to: fileURL, options: .atomicWrite)
    }

    /// Loads purchases from disk. Returns an empty array on first launch.
    func load() throws -> [Purchase] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return []   // Normal on first launch — no file yet
        }
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode([Purchase].self, from: data)
    }

    /// Removes the persistence file (useful for testing / debug reset).
    func deleteAll() throws {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        try FileManager.default.removeItem(at: fileURL)
    }
}
