//
//  AddPlayerPacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 03/12/25.
//

struct AddPlayerPacket: Packet {
    static let packetType: PacketType = .player
    
    var player: Player
}
