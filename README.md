# 🎵 Music Player Monorepo

Este é um projeto monorepo que consiste em um servidor de música em C# e um cliente mobile/desktop em Flutter, utilizando **WebSockets** para controle sincronizado de reprodução.

## 📂 Estrutura do Projeto

```text
.
├── music_player_server/   # Backend (C# .NET Core)
└── music_player_client/   # Frontend (Flutter)
```

---

## 🛠️ Tecnologias Utilizadas

- **Backend:** .NET 8.0/9.0 (C#) com suporte a WebSockets nativo.
- **Frontend:** Flutter & Dart.
- **Protocolos:** HTTP (para listagem) e WebSockets (para eventos de play/pause/sync em tempo real).

---

## 🛠️ Pré-requisitos

**Backend (C#)**

- .NET SDK (8.0 ou superior)
- IDE: Visual Studio 2022, VS Code ou JetBrains Rider

**Frontend (Flutter)**

- Flutter SDK
- Android Studio / Xcode / VS Code

---

## 🚀 Como Rodar o Backend (C#)

O servidor é responsável por gerenciar a biblioteca de músicas e as conexões de socket.

1.  Navegue até a pasta do servidor:
    ```bash
    cd music_player_server
    ```
2.  Restaure as dependências do .NET:
    ```bash
    dotnet restore
    ```
3.  Inicie a aplicação:
    ```bash
    dotnet run
    ```
    *   O servidor estará disponível em: `http://localhost:8181`
    *   O endpoint do socket será: `ws://localhost:5000/ws` (ou conforme configurado no seu `Program.cs`).

---

## 📱 Como Rodar o Frontend (Flutter)

O cliente se conecta ao servidor para buscar as músicas e sincronizar o estado do player.

1.  Navegue até a pasta do cliente:
    ```bash
    cd music_player_client
    ```
2.  Instale os pacotes do Flutter:
    ```bash
    flutter pub get
    ```
3.  **Configuração de IP:**
    - Se estiver usando um **emulador Android**, aponte o servidor para `10.0.2.2`.
    - Se estiver usando um **dispositivo físico**, use o endereço IP da sua máquina na rede local (ex: `192.168.1.15`).
4.  Execute o app:
    ```bash
    flutter run
    ```

---

## 📡 Fluxo de Comunicação Web Socket

Para garantir que todos os clientes conectados saibam o que está tocando, o servidor C# processa mensagens no seguinte formato:

- **Client -> Server:** `{"command": "PLAY", "song_id": "001"}`
- **Server -> Client:** `{"event": "PLAYER_STARTED", "timestamp": "00:45"}`

---

## 📄 Licença

Este projeto é distribuído sob a licença MIT. Veja o arquivo `LICENSE` para mais detalhes.
