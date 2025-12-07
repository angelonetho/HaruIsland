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
    
    var body: some View {
        if showGameScene {
            ContentView(nickname: nickname)
        } else {
            ZStack {
                Color("backgroundColor")
                    .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                    
                    VStack() {
                        Text("How would you like to be called on the island?")
                            .font(.yusei(size: 24))
                            .foregroundStyle(Color("darkColor"))
                        
                        TextInputView(value: $nickname, prompt: "")
                            .onSubmit {
                                runGame()
                            }
                        
                        Button {
                            runGame()
                        } label: {
                            Text("Connect")
                        }.buttonStyle(.bordered)
                        
                    }
                    
                    Spacer()
                    
                    Text("Copyright 2025 Angelo Netho. All rights reserved.")
                        .font(.yusei(size: 24))
                        .foregroundStyle(Color("darkColor"))
                }
                .padding()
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
    }
}

#Preview {
    ConnectionView()
}
