// StatCard.swift
// ScanSave
//
// Reusable dashboard metric card.

import SwiftUI

struct StatCard: View {
    let title: String
    let value: Double
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value, format: .currency(code: "USD"))
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
    }
}

#Preview {
    HStack(spacing: 12) {
        StatCard(title: "This Month", value: 134.99, icon: "calendar", color: .appPrimary)
        StatCard(title: "All Time",   value: 1299.45, icon: "bag.fill",  color: .blue)
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
