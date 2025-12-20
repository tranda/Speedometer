//
//  SpeedometerApp.swift
//  Speedometer Watch App
//
//  Created by Zoran Trandafilovic on 27.6.25..
//

import SwiftUI

@main
struct Speedometer_Watch_AppApp: App {
    @StateObject private var speedManager = SpeedManager()
    @StateObject private var sessionStorage = SessionStorage()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                TabView {
                    ContentView(speedManager: speedManager)
                    ChartView(speedManager: speedManager)
                    HistoryListView(sessionStorage: sessionStorage)
                }
                .tabViewStyle(.verticalPage)
            }
            .onAppear {
                speedManager.sessionStorage = sessionStorage
            }
        }
    }
}
