//
//  Player.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 02/12/25.
//

import Foundation

struct Player: Codable {
    let uuid: UUID
    let name: String
    var position: Vector2
    var destination: Vector2
    
    init(uuid: UUID, name: String, positionX: Float, positionY: Float, destinationX: Float, destinationY: Float) {
        self.uuid = uuid
        self.name = name
        self.position = Vector2(x: positionX, y: positionY)
        self.destination = Vector2(x: destinationX, y: destinationY)
    }
    
    // TODO: Isso aqui é gambiarra porque o servidor manda o objeto player de um jeito estranho!
    
    enum CodingKeys: String, CodingKey {
        case uuid
        case name
        case x
        case y
        case destinationX
        case destinationY
    }
    
    init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            uuid = try container.decode(UUID.self, forKey: .uuid)
            name = try container.decode(String.self, forKey: .name)
            
            let x = try container.decode(Float.self, forKey: .x)
            let y = try container.decode(Float.self, forKey: .y)
            position = Vector2(x: x, y: y)
            
            let destX = try container.decode(Float.self, forKey: .destinationX)
            let destY = try container.decode(Float.self, forKey: .destinationY)
            destination = Vector2(x: destX, y: destY)
        }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(uuid, forKey: .uuid)
        try container.encode(name, forKey: .name)
        try container.encode(position.x, forKey: .x)
        try container.encode(position.y, forKey: .y)
        try container.encode(destination.x, forKey: .destinationX)
        try container.encode(destination.y, forKey: .destinationY)
    }
    
}
