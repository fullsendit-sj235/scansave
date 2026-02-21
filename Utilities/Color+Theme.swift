// Color+Theme.swift
// ScanSave
//
// Centralised brand colours and minor Double helpers.
// Keeping colours here avoids magic literals scattered across views.

import SwiftUI

extension Color {
    /// Primary interactive colour — buttons, tab tint, highlights.
    static let appPrimary = Color(red: 0.11, green: 0.44, blue: 0.95)

    /// Positive savings indicator colour.
    static let savingsGreen = Color(red: 0.13, green: 0.77, blue: 0.44)
}

extension Double {
    /// Rounds the value to `places` decimal places.
    func rounded(toDecimalPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}
