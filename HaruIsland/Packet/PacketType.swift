//
//  PacketType.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

enum PacketType: String, Codable {
    case player = "PLAYER"
    case playerMovement = "PLAYER_MOVEMENT"
    case playerPosition = "PLAYER_POSITION"
    case addPlayer = "ADD_PLAYER"
    case removePlayer = "REMOVE_PLAYER"
    case chatMessage = "CHAT_MESSAGE"
    case room = "ROOM"
    case newConnection = "NEW_CONNECTION"
}
