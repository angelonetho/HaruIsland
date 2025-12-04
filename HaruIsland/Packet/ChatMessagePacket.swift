//
//  ChatMessagePacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 04/12/25.
//

import Foundation

struct ChatMessagePacket: Packet {
    static var packetType: PacketType = .chatMessage
    
    var packetType: String = packetType.rawValue
    var playerUuid: UUID
    var message: String

    
    
}

