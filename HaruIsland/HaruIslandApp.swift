//
//  HaruIslandApp.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 21/10/25.
//

import SwiftUI

@main
struct HaruIslandApp: App {
    var body: some Scene {
        WindowGroup {
            ConnectionView()
        }.defaultSize(CGSize(width: 1520, height: 960))
            .windowResizability(.automatic)
    }
}
