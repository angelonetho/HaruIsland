//
//  Packet.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

protocol Packet: Codable {
    
    static var packetType: PacketType { get }
}

