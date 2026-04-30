//
//  ChatTextInputView.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 06/12/25.
//

import SwiftUI

public struct ChatTextInputView: View {
    @Binding var value: String
    let prompt: String
    
    @FocusState var isFocused: Bool
    
    public var body: some View {
        
        TextField(text: $value) {
            Text(prompt).foregroundStyle(.gray)
        }
        .focused($isFocused)
        .foregroundStyle(.black)
        .padding(.horizontal, 12)
        .font(.yusei(size: 12))
        //.frame(width: 412)
        .frame(minHeight: 32)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color("shadowColor"))
                .overlay(
                    UnevenRoundedRectangle(
                        cornerRadii: RectangleCornerRadii(
                            topLeading: 3,
                            bottomLeading: 6,
                            bottomTrailing: 6,
                            topTrailing: 3
                        )
                    )
                    .fill(.white)
                    .padding(.top, 4)
                    .padding(.horizontal, 3)
                    , alignment: .bottom
                )
        )
        .cornerRadius(6)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .inset(by: 1)
                .stroke(Color("darkColor"), lineWidth: 2)
        )
        .overlay(
            Group {
                if isFocused {
                    RoundedRectangle(cornerRadius: 6)
                        .inset(by: 0)
                        .stroke(Color("aquaColor"), lineWidth: 1)
                }
            }
        )
    }
}

#Preview {
    ChatTextInputView(value: .constant(""), prompt: "Digite sua mensagem...")
        .frame(width: 368, height: 32)
        .padding()
}

