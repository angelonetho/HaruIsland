//
//  CustomButton.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 07/12/25.
//

import SwiftUI

struct CustomButton: View {
    let action: () -> Void
    let title: String
    let width: CGFloat
    
    init(title: String = "Button", width: CGFloat = 232, action: @escaping () -> Void) {
        self.title = title
        self.width = width
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.mochiyPopOne(size: 32))
                .foregroundStyle(.white)
                .stroke(color: Color("darkColor"), width: 1.7)
                .offset(x: 0, y: -4)
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(CustomButtonStyle(width: width))
    }
}

struct CustomButtonStyle: ButtonStyle {
    
    let width: CGFloat
    @State private var isHovered = false
    
    init(width: CGFloat = 232) {
        self.width = width
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.yusei(size: 32))
            .frame(width: width)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.black)
                    .opacity(0.3)
                    .overlay(
                        UnevenRoundedRectangle(
                            cornerRadii: RectangleCornerRadii(
                                topLeading: 16,
                                bottomLeading: 12,
                                bottomTrailing: 12,
                                topTrailing: 16
                            )
                        )
                        .fill(
                            isHovered
                            ? AnyShapeStyle(Color(red: 0, green: 0.82, blue: 1))
                            : AnyShapeStyle(LinearGradient(
                                stops: [
                                    Gradient.Stop(color: Color(red: 0.45, green: 0.9, blue: 1), location: 0.25),
                                    Gradient.Stop(color: Color(red: 0, green: 0.82, blue: 1), location: 1.00),
                                ],
                                startPoint: UnitPoint(x: 0.5, y: 0),
                                endPoint: UnitPoint(x: 0.5, y: 1)
                            ))
                        )
                        .padding(.bottom, 8)
                        .padding(.horizontal, 6),
                        alignment: .top
                    )
            )
            .background(
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: Color(red: 0.45, green: 0.9, blue: 1), location: 0.25),
                        Gradient.Stop(color: Color(red: 0, green: 0.82, blue: 1), location: 1.00),
                    ],
                    startPoint: UnitPoint(x: 0.5, y: 0),
                    endPoint: UnitPoint(x: 0.5, y: 1)
                )
                
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .inset(by: 2)
                    .stroke(Color("darkColor"), lineWidth: 4)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .onHover { hovering in
                isHovered = hovering
                if hovering {
                    NSCursor.pointingHand.push()
                } else {
                    NSCursor.pop()
                }
            }
    }
}
