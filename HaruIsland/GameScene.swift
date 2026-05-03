//
//  GameScene.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 21/10/25.
//

import SpriteKit
import AppKit
internal import Combine

@MainActor
final class GameScene: SKScene, ObservableObject {
    
    @Published var connectionState: ConnectionState = .disconnected
    @Published var chatHistory: [String] = []
    @Published var currentRoom: Room?
    
    var lastUpdateTime: TimeInterval = 0
    
    struct GameState {
        var player: Player?
        var room: Room?
    }
    
    private var playerNodes: [UUID: PlayerNode] = [:]
    
    var gameState: GameState = GameState()
    
    private var webSocketTask: URLSessionWebSocketTask?
    
    private func connectToServer() {
        guard let url = URL(string: "wss://haru-island-server-test.onrender.com/ws/game") else {
            print("invalid URL")
            return
        }
        
        connectionState = .connecting
        
        let session = URLSession(configuration: .default)
        webSocketTask = session.webSocketTask(with: url)
        
        webSocketTask?.resume()
        
        print("Trying to connect to Haru Island server...")
        
        listen()
        
        webSocketTask?.sendPing { error in
            if let error = error {
                print("Failed to connect: \(error.localizedDescription)")
            } else {
                print("Connected to the server!")
                DispatchQueue.main.async {
                    self.connectionState = .connected
                }
            }
        }
    }
    
    func listen() {
        webSocketTask?.receive { result in
            switch result {
            case .failure(let error):
                print("Error: \(error)")
                DispatchQueue.main.async {
                    self.handleDisconnect()
                }
            case .success(let message):
                switch message {
                case .string(let text):
                    print("Text: \(text)")
                    DispatchQueue.main.async {
                        self.handleReceivedMessage(text)
                    }
                case .data(let data):
                    print("Data: \(data)")
                @unknown default:
                    break
                }
                
                DispatchQueue.main.async {
                    self.listen()
                }
            }
        }
    }
    
    private func handleReceivedMessage(_ message: String) {
        guard let data = message.data(using: .utf8) else { return }
        
        let decoder = JSONDecoder()
        
        do {
            let header = try decoder.decode(PacketHeader.self, from: data)
            
            switch header.packetType {
            case .player:
                let packet = try decoder.decode(PlayerPacket.self, from: data)
                print("RECEBIDO: \(packet)")
                print(packet.player.name)
                self.gameState.player = packet.player
                
            case .room:
                let packet = try decoder.decode(RoomPacket.self, from: data)
                print("RECEBIDO: \(packet)")
                self.gameState.room = packet.room
                self.currentRoom = packet.room
                
            case .playerMovement:
                let packet = try decoder.decode(PlayerMovementPacket.self, from: data)
                print("RECEBIDO: \(packet)")
                self.handlePlayerMovement(packet: packet)
                
            case .playerPosition:
                let packet = try decoder.decode(PlayerPositionPacket.self, from: data)
                print("RECEBIDO: \(packet)")
                self.handlePlayerPosition(packet: packet)
                
            case .addPlayer:
                let packet = try decoder.decode(AddPlayerPacket.self, from: data)
                print("RECEBIDO: \(packet)")
                handleAddPlayer(packet: packet)
                
            case .removePlayer:
                let packet = try decoder.decode(RemovePlayerPacket.self, from: data)
                print("RECEBIDO: \(packet)")
                handleRemovePlayer(packet: packet)
                
            case .chatMessage:
                let packet = try decoder.decode(ChatMessagePacket.self, from: data)
                print("RECEBIDO: \(packet)")
                handleChatMessage(packet: packet)
                
            default:
                print("packetType não identificado ou não implementado ainda: \(header.packetType)")
                break
            }
        } catch {
            print("ta moiado. obs: moiou. Erro: \(error)");
        }
    }
    
    func sendJSON<T: Encodable>(_ object: T) {
        do {
            let data = try JSONEncoder().encode(object)
            guard let jsonString = String(data: data, encoding: .utf8) else { return }
            webSocketTask?.send(.string(jsonString)) { error in
                
                if let error = error {
                    print("Erro ao enviar JSON:", error)
                    DispatchQueue.main.async { self.handleDisconnect() }
                } else {
                    print("JSON enviado:", jsonString)
                }
            }
        } catch {
            print("Falha ao codificar JSON:", error)
        }
    }
    
    private func handleDisconnect() {
        self.connectionState = .disconnected
        print("DESCONECTADO!!!")
    }
    
    private func handleAddPlayer(packet: AddPlayerPacket) {
        guard gameState.room != nil else { return }

        let newPlayer = packet.player

        gameState.room?.players.append(newPlayer)
        currentRoom = gameState.room
    }
    
    private func handleRemovePlayer(packet: RemovePlayerPacket) {
        guard gameState.room != nil else { return }

        if let index = gameState.room?.players.firstIndex(where: { $0.uuid == packet.playerUuid }) {
            gameState.room?.players.remove(at: index)
        }
        currentRoom = gameState.room
    }
    
    private func handlePlayerPosition(packet: PlayerPositionPacket) {
        guard var room = gameState.room else { return }
        
        if let index = room.players.firstIndex(where: { $0.uuid == packet.playerUuid }) {
            room.players[index].position = CGPoint(x: packet.x, y: packet.y)
            gameState.room = room
        }
    }
    
    private func handlePlayerMovement(packet: PlayerMovementPacket) {
        guard var room = gameState.room else { return }
        
        if let index = room.players.firstIndex(where: { $0.uuid == packet.playerUuid }) {
            room.players[index].destination = CGPoint(x: packet.x, y: packet.y)
            gameState.room = room
        }
        
    }
    
    private func handleChatMessage(packet: ChatMessagePacket) {
        guard gameState.room != nil else { return }

        guard let node = playerNodes[packet.playerUuid] else { return }

        node.exhibitChatMessage(message: packet.message)

        let nickname = gameState.room?.players.first(where: { $0.uuid == packet.playerUuid })?.name ?? "?"
        let entry = "\(nickname): \(packet.message)"
        chatHistory.append(entry)
        if chatHistory.count > 7 {
            chatHistory.removeFirst()
        }
    }
    
    public func sendHandShakePacketMessage(nickname: String) {
        
        let message = NewConnectionPacket(nickname: nickname)
        
        print(message)
        
        sendJSON(message)
    }
    
    private func sendPlayerMovementUpdate(position: CGPoint) {
        guard gameState.player != nil else { return }
        
        let message = PlayerMovementPacket(playerUuid: gameState.player!.uuid, x: position.x, y: position.y)
        
        sendJSON(message)
        
        guard var room = gameState.room else { return }
        
        if let index = room.players.firstIndex(where: { $0.uuid == gameState.player?.uuid }) {
            room.players[index].destination = CGPoint(x: position.x, y: position.y)
            gameState.room = room
        }
    }
    
    private func sendPlayerPositionUpdate(position: CGPoint) {
        guard gameState.player != nil else { return }
        
        let message = PlayerPositionPacket(playerUuid: gameState.player!.uuid, x: position.x, y: position.y)
        
        sendJSON(message)
    }
    
    public func sendChatMessage(message: String) {
        guard gameState.player != nil else { return }
        
        let message = ChatMessagePacket(playerUuid: gameState.player!.uuid, message: message)
        
        sendJSON(message)
        
        DispatchQueue.main.async {
            self.handleChatMessage(packet: message)
        }
    }
    
    private func renderPlayersInRoom(deltaTime: TimeInterval) {
        guard var room = gameState.room else { return }
        
        let players = room.players
        
        var seenIds = Set<UUID>()
        
        for idx in players.indices {
            var player = room.players[idx]
            let id = player.uuid
            
            seenIds.insert(id)
            
            let screenX = CGFloat(player.position.x)
            let screenY = size.height - CGFloat(player.position.y)
            
            if let node = playerNodes[id] {
                
                node.position = CGPoint(x: screenX, y: screenY)
                
                let dx = CGFloat(player.destination.x - player.position.x)
                let dy = CGFloat(player.destination.y - player.position.y)
                let distance = sqrt(dx * dx + dy * dy)
                
                if distance < 1 {
                    
                    room.players[idx] = player
                    continue
                }
                
                let step = min(300 * CGFloat(CGFloat(deltaTime)), distance)
                
                if distance <= step {
                    player.position.x = player.destination.x
                    player.position.y = player.destination.y
                    room.players[idx] = player
                    continue
                }
                
                player.position.x += CGFloat((dx / distance) * step)
                player.position.y += CGFloat((dy / distance) * step)
                
                let posPoint = CGPoint(x: CGFloat(player.destination.x), y: CGFloat(player.destination.y))
                
                if (player.uuid == gameState.player?.uuid && distance < 10) {
                    sendPlayerPositionUpdate(position: posPoint)
                }
                
                room.players[idx] = player
            } else {
                let node = PlayerNode(player: player)
                
                node.position = CGPoint(x: screenX, y: screenY)
                node.zPosition = 1
                addChild(node)
                
                playerNodes[id] = node
            }
        }
        
        let idsToRemove = playerNodes.keys.filter { !seenIds.contains($0) }
        
        idsToRemove.forEach { id in
            playerNodes[id]?.removeFromParent()
            playerNodes.removeValue(forKey: id)
        }
        
        gameState.room = room
    }
    
    override func update(_ currentTime: TimeInterval) {
        super.update(currentTime)
        
        let deltaTime: TimeInterval
        
        if lastUpdateTime == 0 {
            deltaTime = 0
        } else {
            deltaTime = currentTime - lastUpdateTime
        }
        
        lastUpdateTime = currentTime
        
        renderPlayersInRoom(deltaTime: deltaTime)
    }
    
    override func didMove(to view: SKView) {
        
        self.size = CGSize(width: 1520, height: 960)
        scaleMode = .aspectFit
        backgroundColor = .clear
        
        let backgroundImage = SKSpriteNode(imageNamed: "room")
        backgroundImage.position = CGPoint(x: size.width/2, y: size.height/2)
        backgroundImage.zPosition = -1
        
        backgroundImage.size = self.size
        
        addChild(backgroundImage)
        
        connectToServer()
    }
    
    func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
    }

    override func willMove(from view: SKView) {
        disconnect()
    }
    
    override func mouseDown(with event: NSEvent) {
        let location = event.location(in: self)
        let fixedLocation = CGPoint(x: location.x, y: size.height - location.y)

        if let nsImage = NSImage(named: "roomHitbox") {
            var rect = CGRect(origin: .zero, size: nsImage.size)
            if let cgImage = nsImage.cgImage(forProposedRect: &rect, context: nil, hints: nil) {
                if isPixelTargetGreen(at: fixedLocation, in: cgImage) {
                    sendPlayerMovementUpdate(position: fixedLocation)
                }
            }
        }
    }
}

