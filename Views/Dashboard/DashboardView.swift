// DashboardView.swift
// ScanSave
//
// Tab 3 — spending and savings summary.
//
// Layout:
//  • Two StatCards (this month / all time)
//  • Missed savings highlight card
//  • 7-day bar chart (Swift Charts, iOS 16+)
//  • Recent purchases list (last 5)
//
// Swift Charts requires iOS 16+.  The view degrades gracefully on iOS 15
// by hiding only the chart section.  Set minimum deployment target to iOS 16
// in Xcode project settings to use all features.

import SwiftUI
import Charts

struct DashboardView: View {

    @EnvironmentObject var purchaseStore: PurchaseStore

    var body: some View {
        NavigationStack {
            Group {
                if purchaseStore.purchases.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            spendingRow
                            missedSavingsCard
                            if #available(iOS 16.0, *) {
                                spendingChart
                            }
                            recentSection
                        }
                        .padding()
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
        }
    }

    // MARK: - Spending Row

    private var spendingRow: some View {
        HStack(spacing: 12) {
            StatCard(
                title: "This Month",
                value: purchaseStore.totalThisMonth,
                icon: "calendar",
                color: .appPrimary
            )
            StatCard(
                title: "All Time",
                value: purchaseStore.totalLifetimeSpent,
                icon: "bag.fill",
                color: .blue
            )
        }
    }

    // MARK: - Missed Savings Card

    private var missedSavingsCard: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Label("Total Missed Savings", systemImage: "arrow.down.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(purchaseStore.totalMissedSavings, format: .currency(code: "USD"))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.savingsGreen)

                Text("across \(purchaseStore.analyzedPurchasesCount) analysed purchases")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 52))
                .foregroundStyle(.savingsGreen.opacity(0.25))
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
    }

    // MARK: - Spending Chart (iOS 16+)

    @available(iOS 16.0, *)
    private var spendingChart: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Last 7 Days")
                .font(.headline)
                .padding(.horizontal, 2)

            Chart(last7DaysData) { entry in
                BarMark(
                    x: .value("Day",    entry.label),
                    y: .value("Spent",  entry.amount)
                )
                .foregroundStyle(
                    entry.amount > 0
                        ? Color.appPrimary.gradient
                        : Color.secondary.opacity(0.2).gradient
                )
                .cornerRadius(6)
                .annotation(position: .top, alignment: .center) {
                    if entry.amount > 0 {
                        Text(entry.amount, format: .currency(code: "USD").precision(.fractionLength(0)))
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 170)
            .chartYAxis {
                AxisMarks(format: .currency(code: "USD").precision(.fractionLength(0)))
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            // Ensure chart always shows a sensible scale even with zero data
            .chartYScale(domain: 0...(maxDailySpend * 1.25 + 1))
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
    }

    // MARK: - Recent Purchases

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Purchases")
                .font(.headline)
                .padding(.horizontal, 2)

            ForEach(purchaseStore.purchases.prefix(5)) { purchase in
                PurchaseRowView(purchase: purchase)
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.04), radius: 5, y: 2)
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer()

            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 68))
                .foregroundStyle(.quaternary)

            VStack(spacing: 6) {
                Text("No Data Yet")
                    .font(.title2.bold())

                Text("Scan your first product to see\nspending insights and savings here.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Chart Data Helpers

    private struct DayEntry: Identifiable {
        let id   = UUID()
        let label: String
        let amount: Double
    }

    private var last7DaysData: [DayEntry] {
        let calendar  = Calendar.current
        let today     = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"

        return (0..<7).reversed().map { offset in
            let date  = calendar.date(byAdding: .day, value: -offset, to: today)!
            let total = purchaseStore.purchases
                .filter { calendar.isDate($0.date, inSameDayAs: date) }
                .reduce(0) { $0 + $1.paidPrice }
            return DayEntry(label: formatter.string(from: date), amount: total)
        }
    }

    private var maxDailySpend: Double {
        last7DaysData.map { $0.amount }.max() ?? 0
    }
}

#Preview {
    DashboardView()
        .environmentObject(PurchaseStore())
}
