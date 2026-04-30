//
//  ContentView.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 21/10/25.
//

import SwiftUI
import SpriteKit
internal import Combine

struct ContentView: View {
    
    let nickname: String
    
    @Binding var showGameScene: Bool
    
    @State private var chatMessage: String = ""
    @StateObject private var gameScene = GameScene()
    @State private var hasHandshaked = false
    @State private var disconnected = false
    @State private var keyboardHeight: CGFloat = 0
    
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
                    .onChange(of: gameScene.connectionState) { oldValue, newValue in
                        if newValue == .connected && !hasHandshaked {
                            print("publishing handshake")
                            gameScene.sendHandShakePacketMessage(nickname: nickname)
                            hasHandshaked = true
                        }
                        if newValue == .disconnected {
                            disconnected = true
                        }
                    }
                
                // Teclado sobreposto dentro da cena, com padding dinâmico
                VStack {
                    Spacer()
                    HStack {
                        TextInputView(value: $chatMessage, prompt: "Digite sua mensagem...")
                            .onSubmit {
                                sendMessage()
                            }
                            .frame(width: 368, height: 32)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, keyboardHeight > 0 ? keyboardHeight + 32 : 32)
                    // ↑ 32px do fundo da cena quando fechado,
                    //   sobe junto com o teclado quando aberto
                }
                .frame(maxWidth: 1520)
                .animation(.easeOut(duration: 0.25), value: keyboardHeight)
                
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
        }
        .ignoresSafeArea()
        .onReceive(keyboardPublisher) { height in
            keyboardHeight = height
        }
    }
    
    // Publisher que emite a altura do teclado (0 quando fecha)
    var keyboardPublisher: AnyPublisher<CGFloat, Never> {
        Publishers.Merge(
            NotificationCenter.default
                .publisher(for: UIResponder.keyboardWillShowNotification)
                .compactMap { $0.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect }
                .map { $0.height },
            NotificationCenter.default
                .publisher(for: UIResponder.keyboardWillHideNotification)
                .map { _ in CGFloat(0) }
        )
        .eraseToAnyPublisher()
    }
}
