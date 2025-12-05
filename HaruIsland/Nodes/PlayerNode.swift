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
    let chatContainer: SKShapeNode
    let chatMessage: SKLabelNode
    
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
        
        self.chatContainer = SKShapeNode(rectOf: CGSize(width: 100, height: 30))
        self.chatMessage = SKLabelNode(text: "")
        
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
        
        chatMessage.fontName = "Arial"
        chatMessage.fontSize = 24
        chatMessage.horizontalAlignmentMode = .center
        chatMessage.verticalAlignmentMode = .center
        chatMessage.fontColor = .black.withAlphaComponent(0.8)

        chatContainer.fillColor = .white.withAlphaComponent(0.8)
        chatContainer.position = CGPoint(x: 0, y: sprite.size.height / 2 + 36)
        chatContainer.zPosition = 10
        addChild(chatContainer)
        
        chatContainer.addChild(chatMessage)
        
        chatContainer.alpha = 0.0
        
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func exhibitChatMessage(message: String) {
        chatContainer.removeAllActions()
        chatMessage.removeAllActions()
        
        self.chatMessage.text = message
        
        let textSize = chatMessage.frame.size
        
        let padding: CGFloat = 16
        let containerWidth = textSize.width + padding * 2
        let containerHeight = textSize.height + padding * 1
        
        chatContainer.path = CGPath(
            roundedRect: CGRect(x: -containerWidth / 2, y: -containerHeight/2, width: containerWidth, height: containerHeight),
            cornerWidth: 8,
            cornerHeight: 10,
            transform: nil
        )
        
        chatContainer.alpha = 1.0
        chatMessage.alpha = 1.0
        
        let fadeOut = SKAction.sequence([
            SKAction.wait(forDuration: 3.0),
            SKAction.fadeOut(withDuration: 0.3)
        ])
        
        chatContainer.run(fadeOut)
        chatMessage.run(fadeOut)
        
    }
    
    func updateVisualPositionDuringMovement(delta: TimeInterval) {
    }
}
