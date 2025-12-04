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
    var position: CGPoint
    var destination: CGPoint
    
    init(uuid: UUID, name: String, positionX: CGFloat, positionY: CGFloat, destinationX: CGFloat, destinationY: CGFloat) {
        self.uuid = uuid
        self.name = name
        self.position = CGPoint(x: positionX, y: positionY)
        self.destination = CGPoint(x: destinationX, y: destinationY)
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
            
            let x = try container.decode(CGFloat.self, forKey: .x)
            let y = try container.decode(CGFloat.self, forKey: .y)
            position = CGPoint(x: x, y: y)
            
            let destX = try container.decode(CGFloat.self, forKey: .destinationX)
            let destY = try container.decode(CGFloat.self, forKey: .destinationY)
            destination = CGPoint(x: destX, y: destY)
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
