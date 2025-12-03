//
//  PlayerPacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

struct PlayerPacket: Packet {
    static let packetType: PacketType = .player
    
    var player: Player
}
