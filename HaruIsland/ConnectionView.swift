//
//  ConnectionView.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 05/12/25.
//

import SwiftUI

struct ConnectionView: View {
    
    private func runGame() {
        if !nickname.isEmpty {
            showGameScene = true
        }
    }
    
    @State private var nickname: String = ""
    @State private var showGameScene: Bool = false
    @FocusState private var nicknameFocused: Bool
    
    var body: some View {
        
            ZStack {
                Color("backgroundColor")
                    .ignoresSafeArea()
                
                VStack {
                    if showGameScene {
                        ContentView(nickname: nickname, showGameScene: $showGameScene)
                    } else {
                        VStack(spacing:32) {
                            Spacer()
                            Image("logo")
                                .resizable()
                                .scaledToFit()
                                .frame(width:360)
                            
                            VStack(spacing: 16) {
                                Text("How would you like to be called on the island?")
                                    .font(.yusei(size: 24))
                                    .foregroundStyle(Color("darkColor"))
                                
                                TextInputView(value: $nickname, prompt: "", isFocused: $nicknameFocused)
                                    .frame(width: 412)
                                    .onSubmit {
                                        runGame()
                                    }
                                    
                            }
                            
                            CustomButton(title: "Connect", action: runGame)
                            
                            Spacer()
                            
                            Text("Copyright 2025-2026 Angelo Netho. All rights reserved.")
                                .font(.yusei(size: 24))
                                .foregroundStyle(.black)
                                .opacity(0.7)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(64)
                        .background(
                            EllipticalGradient(
                                stops: [
                                    Gradient.Stop(color: Color(red: 1, green: 0.93, blue: 0.76), location: 0.00),
                                    Gradient.Stop(color: Color(red: 0.94, green: 0.79, blue: 0.44), location: 1.00),
                                ],
                                center: UnitPoint(x: 0.5, y: 0.5)
                            )
                        )
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .aspectRatio(1520.0/960.0, contentMode: .fit)
                .padding(32)
            }
           
        }
    }



#Preview {
    ConnectionView()
}
