//
//  RoomPacket.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

struct RoomPacket: Packet {
    static var packetType: PacketType = .room
    
    var room: Room
}
