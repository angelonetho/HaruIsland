//
//  ChatHistoryButton.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/05/26.
//

import SwiftUI

struct ChatHistoryButton: View {
    let action: () -> Void
    let messages: [String]
    @State private var isOpen = false

    init(messages: [String] = [], action: @escaping () -> Void) {
        self.messages = messages
        self.action = action
    }

    private let buttonHeight: CGFloat = 38
    private let panelHeight: CGFloat = 256

    var body: some View {
        VStack(spacing: 0) {
            ChatHistoryPanel(messages: messages)

            Button(action: {
                withAnimation(.spring(duration: 0.4)) {
                    isOpen.toggle()
                }
                action()
            }) {
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color("darkColor"))
                        .frame(width: 16, height: 4)
                    DownwardTriangle()
                        .fill(Color("darkColor"))
                        .frame(width: 16, height: 12)
                }
                .rotationEffect(.degrees(isOpen ? 180 : 0))
                .padding(.bottom, 6)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(CustomChatHistoryButtonStyle())
        }
        .frame(maxWidth: 592)
        .frame(height: isOpen ? panelHeight + buttonHeight : buttonHeight, alignment: .bottom)
        .clipped()
        .animation(.spring(duration: 0.4), value: isOpen)
    }
}

struct ChatHistoryPanel: View {
    let messages: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(messages, id: \.self) { entry in
                let parts = entry.split(separator: ":", maxSplits: 1)
                let prefix = parts.count > 0 ? String(parts[0]) + ":" : entry
                let body   = parts.count > 1 ? String(parts[1]) : ""
                Text("\(Text(prefix).foregroundStyle(Color("darkColor")))\(Text(body).foregroundStyle(Color.black))")
                    .font(.yusei(size: 20))
            }
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .frame(height: 256)
        .background(.white.opacity(0.9))
        .clipShape(
            UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(
                topLeading: 0,
                bottomLeading: 16,
                bottomTrailing: 16,
                topTrailing: 0
            ))
        )
        .overlay(
            ThreeSidedBorder(cornerRadius: 16, insetAmount: 2)
                .stroke(Color("darkColor"), lineWidth: 4)
        )
    }
}

struct DownwardTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct ThreeSidedBorder: Shape {
    var cornerRadius: CGFloat
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        var path = Path()
        path.move(to: CGPoint(x: r.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: r.minX, y: r.maxY - cornerRadius))
        path.addQuadCurve(
            to: CGPoint(x: r.minX + cornerRadius, y: r.maxY),
            control: CGPoint(x: r.minX, y: r.maxY)
        )
        path.addLine(to: CGPoint(x: r.maxX - cornerRadius, y: r.maxY))
        path.addQuadCurve(
            to: CGPoint(x: r.maxX, y: r.maxY - cornerRadius),
            control: CGPoint(x: r.maxX, y: r.maxY)
        )
        path.addLine(to: CGPoint(x: r.maxX, y: rect.minY))
        return path
    }
}

struct CustomChatHistoryButtonStyle: ButtonStyle {

    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        let bottomShape = UnevenRoundedRectangle(
            cornerRadii: RectangleCornerRadii(
                topLeading: 0,
                bottomLeading: 16,
                bottomTrailing: 16,
                topTrailing: 0
            )
        )

        configuration.label
            .frame(width: 160, height: 38)
            .background(
                bottomShape
                    .fill(Color(white: 0.72))
                    .overlay(
                        UnevenRoundedRectangle(
                            cornerRadii: RectangleCornerRadii(
                                topLeading: 0,
                                bottomLeading: 14,
                                bottomTrailing: 14,
                                topTrailing: 0
                            )
                        )
                        .fill(
                            isHovered
                            ? AnyShapeStyle(Color(white: 0.95))
                            : AnyShapeStyle(LinearGradient(
                                stops: [
                                    .init(color: .white, location: 0),
                                    .init(color: Color(white: 0.92), location: 1),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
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
                        .init(color: .white, location: 0),
                        .init(color: Color(white: 0.92), location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .clipShape(bottomShape)
            .overlay(
                ThreeSidedBorder(cornerRadius: 16, insetAmount: 2)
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
