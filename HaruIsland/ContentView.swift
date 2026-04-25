//
//  ContentView.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 21/10/25.
//

import SwiftUI
import SpriteKit

struct ContentView: View {
    
    let nickname: String
    
    @Binding var showGameScene: Bool
    
    @State private var chatMessage: String = ""
    @StateObject private var gameScene = GameScene()
    @State private var hasHandshaked = false
    @State private var disconnected = false
    
    private func sendMessage() {
        guard !chatMessage.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        gameScene.sendChatMessage(message: chatMessage)
        
        chatMessage = ""
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .center) {
                Color("backgroundColor")
                    .ignoresSafeArea()
                
                SpriteView(scene: gameScene, options: [.allowsTransparency])
                    .aspectRatio(1520.0/960.0, contentMode: .fill)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea()
                    .onChange(of: gameScene.connectionState) {
                        oldValue, newValue in
                        
                        if newValue == .connected && !hasHandshaked{
                            print("publishing handshake")
                            gameScene.sendHandShakePacketMessage(nickname: nickname)
                            hasHandshaked = true
                        }
                        
                        if newValue == .disconnected{
                            disconnected = true
                        }
                    }
                
                VStack {
                    Spacer()
                    HStack {
                        TextInputView(value: $chatMessage, prompt: "Digite sua mensagem...")
                            .onSubmit {
                                sendMessage()
                            }
                            .frame(width: 368, height: 32)
                    }
                    .padding()
                }
                .frame(maxWidth: 1520)
                
                if disconnected {
                    Color(.black).opacity(0.3)
                    VStack {
                        Text("Connection Lost")
                            .font(.yusei(size: 24))
                        CustomButton(title: "Reload", action: {
                            disconnected = false
                            hasHandshaked = false
                            showGameScene = false
                        })
                    }
                }
                
            }
        }.ignoresSafeArea()
    }
}
