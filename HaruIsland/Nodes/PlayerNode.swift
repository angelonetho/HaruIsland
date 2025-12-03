//
//  PlayerNode.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 03/12/25.
//

import SpriteKit

class PlayerNode: SKSpriteNode {
    
    let player: Player
    
    init(player: Player) {
        self.player = player
        
        let texture = SKTexture(imageNamed: "haru")
        let scale: CGFloat = 0.075
        let scaledSize = CGSize(
            width: texture.size().width * scale,
            height: texture.size().height * scale
        )
        
        super.init(texture: texture, color: .clear, size: scaledSize)
        
        let nicknameLabel = SKLabelNode(text: player.name)
        nicknameLabel.fontSize = 22
        nicknameLabel.fontColor = .black
        nicknameLabel.fontName = "Arial"
        nicknameLabel.horizontalAlignmentMode = .center
        nicknameLabel.verticalAlignmentMode = .bottom
        nicknameLabel.position = CGPoint(x: 0, y: size.height * -1 + 24)
        nicknameLabel.zPosition = 2
        
        addChild(nicknameLabel)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
}

