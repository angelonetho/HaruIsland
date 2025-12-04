//
//  PlayerMovementPacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

import Foundation

struct PlayerMovementPacket : Packet {
    static var packetType: PacketType = .playerMovement
    
    var packetType: String = packetType.rawValue
    var playerUuid: UUID
    var x: CGFloat
    var y: CGFloat
}
