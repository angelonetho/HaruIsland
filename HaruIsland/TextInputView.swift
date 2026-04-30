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
        .padding(.horizontal, 8)
        .font(.yusei(size: 28))
        .frame(width: 412)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("shadowColor"))
                .overlay(
                    UnevenRoundedRectangle(
                        cornerRadii: RectangleCornerRadii(
                            topLeading: 6,
                            bottomLeading: 12,
                            bottomTrailing: 12,
                            topTrailing: 6
                        )
                    )
                    .fill(.white)
                    .padding(.top, 8)
                    .padding(.horizontal, 6)
                    , alignment: .bottom
                )
        )
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .inset(by: 2)
                .stroke(Color("darkColor"), lineWidth: 4)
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

#Preview {
    TextInputView(value: .constant(""), prompt: "Digite sua mensagem...")
        .frame(width: 368, height: 32)
        .padding()
}
