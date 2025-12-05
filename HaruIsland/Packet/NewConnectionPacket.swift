//
//  NewConnectionPacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 05/12/25.
//

struct NewConnectionPacket: Packet {
    static var packetType: PacketType = .newConnection
    
    var packetType: String = packetType.rawValue
    var nickname: String = "Rocknatalino"
}

