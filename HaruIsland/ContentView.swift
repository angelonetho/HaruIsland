//
//  ContentView.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 21/10/25.
//

import SwiftUI
import SpriteKit

struct ContentView: View {
    
    @State private var chatMessage: String = ""
    @State private var gameScene = GameScene()
    
    private func sendMessage() {
        guard !chatMessage.isEmpty else { return }
      
        gameScene.sendChatMessage(message: chatMessage)
        
        chatMessage = ""
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .center) {
                Color("backgroundColor")
                    .ignoresSafeArea()
                
                SpriteView(scene: gameScene, options: [.allowsTransparency])
                    .aspectRatio(1520.0/960.0, contentMode: .fit)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    HStack {
                        TextField("Digite sua mensagem...", text: $chatMessage)
                            .textFieldStyle(.roundedBorder)
                            .onSubmit {
                                sendMessage()
                            }
                    }
                    .padding()
                }.frame(maxWidth: 1520)
                
            }
        }.ignoresSafeArea()
    }
}
