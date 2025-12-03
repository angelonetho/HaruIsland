//
//  PlayerPositionPacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

import Foundation
import CoreGraphics

struct PlayerPositionPacket : Packet {
    static var packetType: PacketType = .playerPosition
    
    var packetType: String = packetType.rawValue
    var playerUuid: UUID
    var x: CGFloat
    var y: CGFloat
}
