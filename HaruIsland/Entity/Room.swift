//
//  Room.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

import Foundation

struct Room: Codable {
    let uuid: UUID
    let name: String
    var players: [Player]
}
