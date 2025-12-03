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
        
        return scene
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .center) {
                Color("backgroundColor")
                    .ignoresSafeArea()
                
                SpriteView(scene: scene, options: [.allowsTransparency])
                    .aspectRatio(1520.0/960.0, contentMode: .fit)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea()
                
            }
        }.ignoresSafeArea()
    }
}
