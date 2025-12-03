//
//  RemovePlayerPacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 03/12/25.
//

import Foundation

struct RemovePlayerPacket : Packet {
    static var packetType: PacketType = .removePlayer
    
    var playerUuid: UUID
    
}
