// MainTabView.swift
// ScanSave
//
// Root tab container.  PurchaseStore flows down from ScanSaveApp via
// environmentObject and is available in every child view.

import SwiftUI

struct MainTabView: View {

    @EnvironmentObject var purchaseStore: PurchaseStore

    var body: some View {
        TabView {
            ScanView()
                .tabItem {
                    Label("Scan", systemImage: "barcode.viewfinder")
                }

            PurchasesView()
                .tabItem {
                    Label("Purchases", systemImage: "bag.fill")
                }

            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
        }
        .tint(.appPrimary)
    }
}

#Preview {
    MainTabView()
        .environmentObject(PurchaseStore())
}
