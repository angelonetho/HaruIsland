//
//  TextInputView.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 06/12/25.
//

import SwiftUI

public struct TextInputView: View {
    @Binding var value: String
    let prompt: String
    
    @FocusState var isFocused: Bool
    
    public var body: some View {
        
        TextField(text: $value) {
            Text(prompt).foregroundStyle(.gray)
        }
            .focused($isFocused)
            .foregroundStyle(.black)
            .padding()
            .font(.yusei(size: 22))
            .frame(width: 412, height: 65)
            .background(.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .inset(by: 2)
                    .stroke(Color("darkColor"), lineWidth: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .inset(by: 2)
                    .stroke(.black.opacity(0.7), lineWidth: 4)
            )
            .overlay(
                Group {
                    if isFocused {
                        RoundedRectangle(cornerRadius: 12)
                            .inset(by: 0)
                            .stroke(Color("aquaColor"), lineWidth: 2)
                    }
                }
            )
        
    }
}

