//
//  ContentView.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 21/10/25.
//

import SwiftUI
import SpriteKit
import AppKit

struct ContentView: View {
    
    let nickname: String
    
    @Binding var showGameScene: Bool
    
    @State private var chatMessage: String = ""
    @StateObject private var gameScene = GameScene()
    @State private var hasHandshaked = false
    @State private var disconnected = false
    @State private var connecting = false
    @State private var connectingDots = 0
    @State private var isSettingPopupOpen = false
    @State private var isAdminPanelOpen = false
    @FocusState private var chatFocused: Bool
    @State private var tabMonitor: Any?
    
    private func sendMessage() {
        let trimmed = chatMessage.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        if trimmed == ".admin" {
            isAdminPanelOpen = true
            chatMessage = ""
            return
        }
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
                //.frame(width: geo.size.width, height: geo.size.height)
                //.ignoresSafeArea()
                    .onChange(of: gameScene.connectionState) { oldValue, newValue in
                        if newValue == .connected && !hasHandshaked {
                            print("publishing handshake")
                            gameScene.sendHandShakePacketMessage(nickname: nickname)
                            hasHandshaked = true
                        }
                        if newValue == .disconnected {
                            disconnected = true
                            connecting = false
                        }
                        
                        if newValue == .connecting {
                            connecting = true
                            disconnected = false
                        }
                        
                        if newValue == .connected {
                            connecting = false
                            disconnected = false
                        }
                    }
                
                VStack {
                    ChatHistoryButton(messages: gameScene.chatHistory) {}
                    
                    Spacer()
                }
                
                VStack {
                    HStack{
                        Spacer()
                        CornerButton() {
                            isSettingPopupOpen = true
                        }
                    }
                    Spacer()
                }
                .padding()
                
                VStack {
                    Spacer()
                    HStack {
                        TextInputView(value: $chatMessage, prompt: "Digite sua mensagem...", maxCharacter: 96, isFocused: $chatFocused)
                            .onSubmit {
                                sendMessage()
                            }
                            .frame(width: 368, height: 32)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 32)
                    
                }
                .frame(maxWidth: 1520)
                
                
                
                if isAdminPanelOpen {
                    AdminPanelView(
                        rooms: [gameScene.currentRoom].compactMap { $0 },
                        onClose: { isAdminPanelOpen = false }
                    )
                }
                
                if !disconnected && isSettingPopupOpen {
                    Color(.black).opacity(0.1)
                    VStack {
                        HStack {
                            Text("Settings")
                                .font(.yusei(size: 24))
                                .foregroundStyle(.dark)
                            
                        }
                        CustomButton(title: "Disconnect", width: 332 ,action: {
                            gameScene.disconnect()
                            disconnected = false
                            hasHandshaked = false
                            showGameScene = false
                            isSettingPopupOpen = false
                        })
                        CustomButton(title: "Close Menu", width: 332 ,action: {
                            isSettingPopupOpen = false
                        })
                    }
                    .padding()
                    .background(Color(.background))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                
                if !disconnected && connecting {
                    EllipticalGradient(
                        stops: [
                            Gradient.Stop(color: Color(red: 1, green: 0.93, blue: 0.76), location: 0.00),
                            Gradient.Stop(color: Color(red: 0.94, green: 0.79, blue: 0.44), location: 1.00),
                        ],
                        center: UnitPoint(x: 0.5, y: 0.5)
                    )
                    VStack {
                        HStack(spacing: 0) {
                            Text("Connecting")
                                .font(.yusei(size: 24))
                                .foregroundStyle(.dark)
                            Text(".").opacity(connectingDots >= 1 ? 1 : 0)
                                .font(.yusei(size: 24))
                                .foregroundStyle(.dark)
                            Text(".").opacity(connectingDots >= 2 ? 1 : 0)
                                .font(.yusei(size: 24))
                                .foregroundStyle(.dark)
                            Text(".").opacity(connectingDots >= 3 ? 1 : 0)
                                .font(.yusei(size: 24))
                                .foregroundStyle(.dark)
                        }
                        .onAppear {
                            connectingDots = 1
                            Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
                                guard connecting else { timer.invalidate(); return }
                                connectingDots = connectingDots % 3 + 1
                            }
                        }
                    }
                }
                
                if disconnected {
                    Color(.black).opacity(0.3)
                    VStack {
                        Text("Connection Lost")
                            .font(.yusei(size: 24))
                        CustomButton(title: "Reload", action: {
                            disconnected = false
                            hasHandshaked = false
                            showGameScene = false
                            isSettingPopupOpen = false
                        })
                    }
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            tabMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                if event.keyCode == 48 { // Tab
                    chatFocused = true
                    return nil
                }
                return event
            }
        }
        .onDisappear {
            if let monitor = tabMonitor { NSEvent.removeMonitor(monitor) }
        }
    }
}
