//
//  PlayerNode.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 03/12/25.
//

import SpriteKit

class PlayerNode: SKNode {
    
    var player: Player
    let sprite: SKSpriteNode
    let nicknameLabel: SKLabelNode
    let playerMovementSpeed: CGFloat = 200
    var hasToUpdatePosition: Bool = false
    
    init(player: Player) {
        self.player = player
        
        let texture = SKTexture(imageNamed: "haru")
        let scale: CGFloat = 0.075
        let scaledSize = CGSize(
            width: texture.size().width * scale,
            height: texture.size().height * scale
        )
        
        self.sprite = SKSpriteNode(texture: texture, color: .clear, size: scaledSize)
        self.nicknameLabel = SKLabelNode(text: player.name)
        
        super.init()
        
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        sprite.position = .zero
        addChild(sprite)
        
        nicknameLabel.fontSize = 22
        nicknameLabel.fontColor = .black
        nicknameLabel.fontName = "Arial"
        nicknameLabel.horizontalAlignmentMode = .center
        nicknameLabel.verticalAlignmentMode = .bottom
        nicknameLabel.position = CGPoint(x: 0, y: (sprite.size.height / 2 + 28) * -1)
        nicknameLabel.zPosition = 0
        addChild(nicknameLabel)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updateVisualPositionDuringMovement(delta: TimeInterval) {
        
        let dx = CGFloat(self.player.destination.x - self.player.position.x)
        let dy = CGFloat(self.player.destination.y - self.player.position.y)
        let distance = sqrt(dx * dx + dy * dy)
        
        if (distance < 1) {
            self.hasToUpdatePosition = true
            return
        }
        
        print("DESTINATION: \(self.player.destination)")
        
        let step = min(playerMovementSpeed * CGFloat((CGFloat(delta))), distance)
        
        if (distance <= step) {
            self.player.position.x = self.player.destination.x
            self.player.position.y = self.player.destination.y
            return
        }
        
        self.player.position.x += Float((dx / distance) * step)
        self.player.position.y += Float((dy / distance) * step)
        
    }
}
