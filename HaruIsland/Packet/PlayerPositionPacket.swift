//
//  PlayerPositionPacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

import Foundation

struct PlayerPositionPacket : Packet {
    static var packetType: PacketType = .playerPosition
    
    var playerUuid: UUID
    var x: CGFloat
    var y: CGFloat
}
