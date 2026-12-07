<p align="center">
  <img src="HaruIsland/Assets.xcassets/logo.imageset/Logo-2.png" alt="Haru Island" width="320">
</p>

<p align="center">
  Mundo 2D multiplayer para macOS: você escolhe um apelido, cai numa ilha e vê os outros jogadores andarem e conversarem em tempo real.
</p>

<p align="center">
  <img alt="macOS" src="https://img.shields.io/badge/macOS-nativo-000000?logo=apple&logoColor=white">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-SwiftUI%20%2B%20SpriteKit-F05138?logo=swift&logoColor=white">
  <img alt="WebSocket" src="https://img.shields.io/badge/rede-WebSocket-00D1FF">
  <img alt="Versão" src="https://img.shields.io/badge/vers%C3%A3o-0.4-1B3550">
</p>

<!-- TODO: gravar docs/media/hero.gif e descomentar: ![Duas janelas do Haru Island conectadas ao mesmo servidor](docs/media/hero.gif) -->

É a metade cliente do Haru Island, o mesmo projeto pessoal de estudo do servidor: um app nativo, sem engine de jogo e sem dependências externas, que fala com o servidor por um protocolo JSON próprio sobre WebSocket. O primeiro commit é de dezembro de 2025, quando o app ainda era para iPad; em maio de 2026 ele foi portado para uma experiência nativa de Mac ([`23ef5f9`](../../commit/23ef5f9)). Está em desenvolvimento, na versão 0.4.

**Servidor:** [angelonetho/haru-island-server](https://github.com/angelonetho/haru-island-server)

## O que dá para fazer

- **Entrar com um apelido** de até 12 caracteres, na tela inicial ([`ConnectionView`](HaruIsland/ConnectionView.swift)).
- **Andar pela ilha clicando.** Cliques no mar ou no céu são ignorados: só a área andável da ilha vira movimento.
- **Ver os outros jogadores** entrando, saindo e andando ao vivo, cada um com o apelido embaixo do personagem.
- **Conversar.** `Tab` foca o campo de chat; a mensagem (até 96 caracteres) aparece num balão sobre o personagem por 3 segundos, com quebra de linha.
- **Rever o chat** num painel retrátil no topo da tela, com as 7 últimas mensagens ([`ChatHistoryButton`](HaruIsland/ChatHistoryButton.swift)).
- **Abrir o painel de admin** digitando `.admin` no chat: ele lista as salas e quem está em cada uma ([`AdminPanelView`](HaruIsland/AdminPanelView.swift)).
- **Desconectar** pelo menu de configurações (botão `?` no canto), e **reconectar** pela tela *Connection Lost* quando a conexão cai.

<!-- TODO: gravar as imagens e descomentar
| Entrada | Chat e histórico | Painel de admin |
|:---:|:---:|:---:|
| ![Tela de entrada](docs/media/connection.png) | ![Chat com balões e histórico aberto](docs/media/chat.gif) | ![Painel de admin](docs/media/admin-panel.png) |
-->

## Stack

| | |
|---|---|
| Plataforma | macOS nativo (AppKit para janela, cursor e teclado) <!-- TODO: o target não define MACOSX_DEPLOYMENT_TARGET, então a versão mínima segue o SDK do Xcode. Qual versão mínima do macOS você quer declarar? --> |
| Linguagem | Swift, modo de linguagem 5, com isolamento padrão em `MainActor` e *Approachable Concurrency* ligados no projeto |
| Ferramentas | Xcode 26 |
| UI | SwiftUI |
| Jogo | SpriteKit, embutido no SwiftUI com `SpriteView` |
| Rede | `URLSessionWebSocketTask` |
| Serialização | `Codable` (`JSONEncoder` / `JSONDecoder`) |
| Dependências | Nenhuma. Sem Swift Package Manager, sem CocoaPods |

## Arquitetura

```
HaruIsland/
├── HaruIslandApp.swift      app, registro das fontes e janela sem barra de título
├── ConnectionView.swift     tela do apelido
├── ContentView.swift        tela do jogo: SpriteView + HUD em SwiftUI
├── GameScene.swift          SKScene: WebSocket, estado do jogo e renderização
├── ConnectionState.swift    disconnected / connecting / connected
├── Packet/                  protocolo (um struct por pacote + PacketType)
├── Entity/                  Player e Room, espelhando o servidor
├── Nodes/                   PlayerNode: sprite, apelido e balão de chat
├── Util/                    máscara de colisão e contorno de texto
└── Resources/Fonts/         Yusei Magic e Mochiy Pop One
```

Três peças fazem o app funcionar:

**[`GameScene`](HaruIsland/GameScene.swift)** é ao mesmo tempo um `SKScene` e um `ObservableObject`. É dona do `URLSessionWebSocketTask`, do estado do jogo (`GameState`, com o jogador local e a sala) e do dicionário `playerNodes`, que liga cada UUID ao seu nó na tela. Ela publica para o SwiftUI só três coisas: `connectionState`, `chatHistory` e `currentRoom`.

**[`ContentView`](HaruIsland/ContentView.swift)** cria a cena com `@StateObject`, a exibe num `SpriteView` e desenha por cima o HUD: campo de chat, histórico, botão de configurações, painel de admin e as telas de *Connecting* e *Connection Lost*. É ela que observa `connectionState` e, quando a conexão abre, manda o pacote de handshake com o apelido.

**[`PlayerNode`](HaruIsland/Nodes/PlayerNode.swift)** é um `SKNode` com o sprite do personagem, o rótulo do apelido e o balão de chat, que some sozinho depois de 3 segundos.

### Como um pacote vira um nó na tela

```
   SwiftUI                    GameScene (@MainActor)                    Servidor
                                                                     (Spring Boot)
 ConnectionView                     │                                      │
   apelido + Connect                │                                      │
        │                           │                                      │
        ▼                           │                                      │
 ContentView ── @StateObject ──────►│ didMove(to:) → connectToServer()     │
        ▲                           ├───── handshake wss://…/ws/game ─────►│
        │ connectionState           │      sendPing ok → .connected        │
        │ = .connected              │                                      │
        ├── sendHandShakePacket ───►├───── NEW_CONNECTION {nickname} ─────►│
        │                           │                                      │
        │                           │◄──── PLAYER / ROOM / ADD_PLAYER ─────┤
        │                           │      receive → DispatchQueue.main    │
        │                           │      PacketHeader → packetType       │
        │                           │      decodifica o struct concreto    │
        │                           │      altera gameState.room           │
        │                           │                                      │
        │                           │  update(_:) a cada frame             │
        │                           │   renderPlayersInRoom(deltaTime:)    │
        │                           │    ├─ UUID novo      → PlayerNode    │
        │                           │    ├─ UUID sumiu     → removeFromParent
        │                           │    └─ destino ≠ pos. → anda 300 pt/s │
        │                           │                                      │
        │  clique na ilha           │                                      │
        │  (mouseDown + máscara) ──►├───── PLAYER_MOVEMENT {x, y} ────────►│
        │                           ├───── PLAYER_POSITION ao chegar ─────►│
        │  Enter no chat ──────────►├───── CHAT_MESSAGE {message} ────────►│
        │                           │                                      │
        │◄── @Published ────────────┤  chatHistory, currentRoom,           │
        │    (histórico, admin)     │  connectionState                     │
```

A rede nunca cria nem move nós diretamente. Os handlers de pacote só alteram `gameState.room`; quem transforma esse estado em nós é `renderPlayersInRoom`, chamado a cada frame pelo `update(_:)` da cena, que compara a lista de jogadores com `playerNodes`, cria o que falta, remove o que sobrou e move o resto. A única exceção é o chat, que chama `exhibitChatMessage` direto no nó do remetente.

## Protocolo

JSON puro em frames de texto, com os mesmos oito tipos do servidor. Os nomes em [`PacketType`](HaruIsland/Packet/PacketType.swift) batem um a um com o enum do servidor.

| Pacote | Quando o cliente envia ou recebe | O que faz na tela |
|---|---|---|
| `NEW_CONNECTION` | **Envia** uma vez, quando a conexão abre | Nada ainda: é o pedido para entrar, com o apelido |
| `PLAYER` | **Recebe** logo depois, só ele | Guarda em `gameState.player` quem é o jogador local (o UUID vem do servidor) |
| `ROOM` | **Recebe** logo depois, só ele | Carrega a sala com todos os jogadores; no frame seguinte cada um vira um `PlayerNode` |
| `ADD_PLAYER` | **Recebe** quando alguém entra | Adiciona o jogador à sala; o nó aparece no próximo frame |
| `REMOVE_PLAYER` | **Recebe** quando alguém sai | Tira o jogador da sala; o nó é removido no próximo frame |
| `PLAYER_MOVEMENT` | **Envia** a cada clique válido; **recebe** dos outros | Define o *destino*; o personagem anda até lá |
| `PLAYER_POSITION` | **Envia** ao chegar ao destino; **recebe** dos outros | Define a *posição atual*, corrigindo onde o personagem está |
| `CHAT_MESSAGE` | **Envia** ao apertar Enter; **recebe** dos outros | Mostra o balão sobre o personagem e acrescenta ao histórico |

**Como o cliente decodifica.** Todo pacote que chega é decodificado duas vezes: primeiro como [`PacketHeader`](HaruIsland/Packet/PacketHeader.swift), um struct que só lê o campo `packetType`; depois, com o tipo em mãos, como o struct concreto (`RoomPacket`, `ChatMessagePacket` etc.). O `switch` fica em `handleReceivedMessage`, na [`GameScene`](HaruIsland/GameScene.swift).

**Como o cliente codifica.** Cada pacote é um struct que conforma ao protocolo [`Packet`](HaruIsland/Packet/Packet.swift). Os que o cliente envia carregam uma propriedade `packetType` com o valor em texto do enum, então o `JSONEncoder` já a serializa como campo comum, no mesmo formato que o Jackson produz do lado do servidor:

```json
{"packetType":"PLAYER_MOVEMENT","playerUuid":"…","x":812,"y":640}
```

[`Player`](HaruIsland/Entity/Player.swift) tem `init(from:)` e `encode(to:)` próprios porque o servidor manda posição e destino achatados (`x`, `y`, `destinationX`, `destinationY`), enquanto o cliente guarda dois `CGPoint`.

## Decisões técnicas

### A rede escreve estado; o frame desenha

Os handlers de pacote não tocam em `SKNode`. Eles só alteram `gameState.room`, e `renderPlayersInRoom` reconcilia esse estado com a tela a cada frame. Com isso, criar, remover e mover personagens acontece num único lugar, e a ordem em que os pacotes chegam importa menos: se um `ADD_PLAYER` e um `PLAYER_MOVEMENT` do mesmo jogador chegam antes do próximo frame, o nó já nasce com o destino certo e começa a andar.

### Destino e posição são pacotes diferentes

Um clique não teleporta o personagem. `PLAYER_MOVEMENT` manda só o destino, e cada cliente anda até ele localmente a 300 pontos por segundo, usando o `deltaTime` entre frames para a velocidade não depender da taxa de quadros. Quando o jogador local chega a menos de 10 pontos do destino, o cliente manda um `PLAYER_POSITION` com o ponto final, e quem recebe ajusta a posição atual daquele jogador. O tráfego fica em um pacote por clique, mais a confirmação nos últimos frames do trajeto, em vez de uma posição a cada frame.

O servidor não ecoa os pacotes para quem os enviou, então o cliente aplica o próprio movimento e a própria mensagem de chat localmente, sem esperar resposta (`sendPlayerMovementUpdate` e `sendChatMessage`).

### Área andável definida por uma imagem

<table>
  <tr>
    <td><img src="HaruIsland/Assets.xcassets/room.imageset/room-2.png" alt="Cenário da ilha" width="100%"></td>
    <td><img src="HaruIsland/Assets.xcassets/roomHitbox.imageset/island-hitbox.png" alt="Máscara da área andável" width="100%"></td>
  </tr>
  <tr>
    <td align="center"><code>room</code></td>
    <td align="center"><code>roomHitbox</code></td>
  </tr>
</table>

Em vez de polígonos ou física, a colisão é uma máscara: `roomHitbox` tem exatamente o tamanho da cena (1520 × 960) e pinta de verde a área onde dá para andar. No `mouseDown`, a cena lê o pixel da máscara na posição do clique com [`isPixelTargetGreen`](HaruIsland/Util/CheckPixelColor.swift) e só manda `PLAYER_MOVEMENT` se ele for o verde esperado. Mudar a forma da ilha é trocar uma imagem, sem mexer em código.

### A cena é a fonte da verdade, e o SwiftUI só observa

Não existe view model separado: a [`GameScene`](HaruIsland/GameScene.swift) é o `ObservableObject`. O SwiftUI lê `@Published` para o que precisa mostrar (estado da conexão, histórico do chat, sala no painel de admin) e chama métodos públicos da cena para agir (`sendChatMessage`, `sendHandShakePacketMessage`, `disconnect`). O jogo em si nunca depende do SwiftUI.

### Threading: tudo volta para a main thread

As callbacks do `URLSessionWebSocketTask` chegam fora da main thread. A cena é `@MainActor`, e toda callback (mensagem recebida, erro de envio, ping, falha de recepção) é repassada com `DispatchQueue.main.async` antes de tocar no estado. `listen()` lê uma mensagem por vez e se registra de novo a cada uma recebida. Assim, estado do jogo, nós do SpriteKit e propriedades `@Published` só são alterados numa thread, sem locks.

### Conexão como máquina de três estados

[`ConnectionState`](HaruIsland/ConnectionState.swift) tem `disconnected`, `connecting` e `connected`. A cena entra em `connecting` ao abrir o socket, passa para `connected` quando o primeiro ping é respondido e volta para `disconnected` em qualquer erro de envio ou recepção. A `ContentView` reage a cada transição: manda o handshake uma única vez, mostra a animação de *Connecting* ou a tela de *Connection Lost*, que leva de volta à tela do apelido.

## Como rodar

1. Clone o repositório e abra `HaruIsland.xcodeproj` no Xcode 26.
2. Em **Signing & Capabilities**, troque o *Team* pelo seu.
3. Selecione o scheme **HaruIsland** com o destino **My Mac** e rode (`⌘R`).

O cliente conecta ao servidor hospedado no Render, `wss://haru-island-server-test.onrender.com/ws/game`. O endereço está fixo em `connectToServer()`, na [`GameScene`](HaruIsland/GameScene.swift).

**Para usar um servidor local**, suba o [haru-island-server](https://github.com/angelonetho/haru-island-server) com `./mvnw spring-boot:run` e troque a URL por `ws://localhost:8080/ws/game`.
<!-- TODO: confirmar se ws:// para localhost funciona sem exceção de App Transport Security no Info.plist. -->

**Para testar o multiplayer**, abra uma segunda janela com `⌘N`. Cada janela cria a própria `GameScene` e, com ela, a própria conexão, então duas janelas lado a lado são dois jogadores na mesma ilha.

## Próximos passos

- Termos de uso e política de privacidade ([issue #13](../../issues/13), ainda aberta).
- Tornar a URL do servidor configurável, em vez de fixa no código.
- O painel de admin é uma primeira versão: abre por um comando no chat, sem autenticação, e mostra só a sala em que o cliente está.
- Não há target de testes; a validação até aqui foi manual, com o cliente conectado ao servidor.

## Autoria

Projeto individual de Angelo Andrioli Netho. O servidor que este app consome está em [angelonetho/haru-island-server](https://github.com/angelonetho/haru-island-server).
<!-- TODO: o repositório não tem arquivo LICENSE e o app mostra "All rights reserved". Quer declarar uma licença ou deixar explícito que todos os direitos são reservados? -->
