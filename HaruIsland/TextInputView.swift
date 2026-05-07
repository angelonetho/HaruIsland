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
    var maxCharacter: Int = 64

    @FocusState.Binding var isFocused: Bool

    public var body: some View {

        ZStack(alignment: .leading) {
            if value.isEmpty {
                Text(prompt)
                    .foregroundStyle(.gray)
                    .font(.yusei(size: 28))
                    .padding()
                    .padding(.horizontal, 8)
                    .allowsHitTesting(false)
            }
            TextField("", text: $value)
                .textFieldStyle(.plain)
                .focused($isFocused)
                .foregroundStyle(.black)
                .padding()
                .padding(.horizontal, 8)
                .font(.yusei(size: 28))
                .onChange(of: value) {
                    oldValue, newValue in
                    if newValue.count > maxCharacter {
                        value = String(newValue.prefix(maxCharacter))
                    }
                        
                }
        }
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
    struct Wrapper: View {
        @FocusState var focused: Bool
        var body: some View {
            TextInputView(value: .constant(""), prompt: "Digite sua mensagem...", isFocused: $focused)
                .frame(width: 368, height: 32)
                .padding()
        }
    }
    return Wrapper()
}
