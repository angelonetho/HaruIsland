//
//  ContentView.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 21/10/25.
//

import SwiftUI
import SpriteKit

struct ContentView: View {
    
    private var scene: SKScene {
        let scene = GameScene()
        
        scene.size = CGSize(width: 1520, height: 960)
        scene.scaleMode = .aspectFit
        return scene
    }
    
    var body: some View {
        SpriteView(scene: scene)
            .ignoresSafeArea()
    }
}
