import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;
import 'dart:async';
import 'dart:math';

import 'image_blur_ackground.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music Player Remote',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(title: 'Music Player Remote'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // SUBSTITUA PELO IP DO SEU PC (visto no ipconfig do Windows)
  final String pcIp = "localhost"; // "192.168.1.10";
  final String port = "8181";
  bool _isPlaying = false;
  int _currentVolume = 0;
  String _currentTitle = "";
  String _currentArtist = "";
  String _currentAlbumArtUrl = "";

  List<String> albumArts = [];
  final intervalo = Duration(seconds: 5);

  WebSocketChannel? _channel;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    getAllAssetFiles().then((files) {
      albumArts = files;
    });
    iniciarSorteioAlbumArts();
  }

  void _connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse('ws://$pcIp:$port'));

      _channel!.stream.listen((message) {
        // // Verifica se a mensagem contém o status de reprodução
        // if (message.contains("playing")) {
        //   setState(() {
        //     // Simples verificação de texto para evitar importar pacotes de JSON agora
        //     _isPlaying = message.contains("true");
        //   });
        // }

        // if (message.contains("volume")) {
        //   // Extrai o número do JSON simplificado {"volume": 50}
        //   final RegExp regExp = RegExp(r'\d+');
        //   final match = regExp.firstMatch(message);
        //   if (match != null) {
        //     setState(() {
        //       _currentVolume = int.parse(match.group(0)!);
        //     });
        //   }
        // }

        // if (message.contains("title") && message.contains("artist")) {
        //   _currentTitle = title;
        //   _currentArtist = artist;
        // }

        String title = "";
        String artist = "";

        try {
          // Transforma a String message em um Map (Dicionário)
          final Map<String, dynamic> data = jsonDecode(message);

          if (data.containsKey('title')) {
            title = data['title'];
          }
          if (data.containsKey('artist')) {
            artist = data['artist'];
          }

          if (_currentTitle != title || _currentArtist != artist) {
            // Se o título ou artista mudou, atualize o estado
            setState(() {
              _currentTitle = title;
              _currentArtist = artist;
            });

            // Agora que temos o título e artista, podemos buscar a capa do álbum
            getAlbumArt(_currentTitle, _currentArtist).then((albumArtUrl) {
              if (albumArtUrl != null) {
                // Se a URL da capa for encontrada, atualize o estado para exibir a imagem
                setState(() {
                  // Aqui você pode armazenar a URL da capa em uma variável de estado
                  // e usá-la para exibir a imagem no seu widget.
                  // Por exemplo:
                  _currentAlbumArtUrl = albumArtUrl;
                });
              }
            });
          }

          setState(() {
            // Verifica se as chaves existem no JSON antes de atribuir
            if (data.containsKey('playing')) {
              _isPlaying = data['playing'];
            }
            if (data.containsKey('volume')) {
              _currentVolume = data['volume'];
            }
          });
        } catch (e) {
          debugPrint("Erro ao processar JSON: $e");
        }
      });

      setState(() => _isConnected = true);
    } catch (e) {
      debugPrint("Erro ao conectar: $e");
    }
  }

  void _sendCommand(String command) {
    if (_isConnected && _channel != null) {
      _channel!.sink.add(command);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Conecte-se ao PC primeiro!")),
      );
    }
  }

  @override
  void dispose() {
    _channel?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. Faz o conteúdo (imagem) ocupar a tela toda, inclusive atrás da AppBar
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "Controle Remoto Desktop",
          style: TextStyle(
            color: Colors.white,
            shadows: [
              Shadow(
                offset: Offset(0, 2), // Posição da sombra
                blurRadius: 10.0, // Intensidade do desfoque
                color: Colors.black.withOpacity(0.8), // Sombra bem escura
              ),
            ],
          ),
        ),
        centerTitle: true,
        elevation: 0, // Remove a sombra padrão
        // 2. Define a cor semi-transparente escura
        backgroundColor: Colors.black.withOpacity(0.4),
        actions: [
          IconButton(
            icon: Icon(_isConnected ? Icons.link : Icons.link_off),
            onPressed: _connect,
            color: _isConnected ? Colors.green : Colors.red,
          ),
        ],
      ),
      body: ImageBlurBackground(
        imageUrl: _currentAlbumArtUrl.isNotEmpty
            ? _currentAlbumArtUrl
            : "assets/fundos/fundo.jpg",
        //imagePath: "assets/fundo.jpg",
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Controle de Volume
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildRemoteButton(
                    Icons.volume_down,
                    "VOLUME_DOWN",
                    Colors.orange,
                  ),
                  _buildRemoteButton(
                    Icons.volume_off,
                    "VOLUME_MUTE",
                    Colors.redAccent,
                  ),
                  Badge(
                    label: Text(
                      ' $_currentVolume% ',
                    ), // The number or text shown inside the badge
                    child: _buildRemoteButton(
                      Icons.volume_up,
                      "VOLUME_UP",
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 50),
              // Controle de Mídia
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildRemoteButton(
                    Icons.skip_previous,
                    "MEDIA_PREV",
                    Colors.blue,
                  ),
                  const SizedBox(width: 20),
                  _buildRemoteButton(
                    _isPlaying
                        ? Icons.pause
                        : Icons.play_arrow, // Ícone muda dinamicamente
                    "MEDIA_PLAY_PAUSE",
                    _isPlaying ? Colors.orange : Colors.green,
                    size: 80,
                  ),
                  const SizedBox(width: 20),
                  _buildRemoteButton(
                    Icons.skip_next,
                    "MEDIA_NEXT",
                    Colors.blue,
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Text(
                _isConnected ? "Conectado ao PC" : "Desconectado",
                style: TextStyle(
                  color: _isConnected ? Colors.green : Colors.grey,
                  shadows: [
                    Shadow(
                      offset: const Offset(0, 2), // Posição da sombra
                      blurRadius: 10.0, // Intensidade do desfoque
                      color: Colors.black.withOpacity(0.8), // Sombra bem escura
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 20),
                child: Text(
                  _currentTitle,
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: const Offset(0, 2), // Posição da sombra
                        blurRadius: 10.0, // Intensidade do desfoque
                        color: Colors.black.withOpacity(
                          0.8,
                        ), // Sombra bem escura
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                _currentArtist,
                style: TextStyle(
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      offset: const Offset(0, 2), // Posição da sombra
                      blurRadius: 10.0, // Intensidade do desfoque
                      color: Colors.black.withOpacity(0.8), // Sombra bem escura
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /*
  Widget _buildRemoteButton(
    IconData icon,
    String command,
    Color color, {
    double size = 60,
  }) {
    return InkWell(
      onTap: () => _sendCommand(command),
      borderRadius: BorderRadius.circular(size),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.2),
          border: Border.all(color: color, width: 2),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }
*/
  Widget _buildRemoteButton(
    IconData icon,
    String command,
    Color color, {
    double size = 60,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              0.5,
            ), // Sombra preta para dar contraste
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _sendCommand(command),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black26, // Um fundo preto bem suave dentro do botão
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(icon, color: color, size: size * 0.5),
        ),
      ),
    );
  }

  Future<String?> getAlbumArt(String title, String artist) async {
    final query = Uri.encodeComponent('$title $artist');
    final url = 'https://deezer.com';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'].isNotEmpty) {
          return data['data'][0]['album']['cover_xl']; // Retorna a imagem em alta resolução
        }
      }
    } catch (e) {
      print("Erro ao buscar capa: $e");
    }
    return null;
  }

  Future<List<String>> getAllAssetFiles() async {
    // 1. Carrega o manifesto de todos os assets
    final manifestContent = await rootBundle.loadString('AssetManifest.json');

    // 2. Transforma em Map
    final Map<String, dynamic> manifestMap = json.decode(manifestContent);

    // 3. Filtra apenas os arquivos da pasta desejada
    final filePaths = manifestMap.keys
        .where((String key) => key.startsWith('assets/fundos/'))
        .toList();

    return filePaths; // Lista com ["assets/pasta/1.txt", "assets/pasta/2.json"]
  }

  iniciarSorteioAlbumArts() {
    List<String> disponiveis = List.from(albumArts);
    Random random = Random();

    Timer.periodic(intervalo, (timer) {
      if (disponiveis.isEmpty) {
        disponiveis = List.from(albumArts);
      }

      int index = random.nextInt(disponiveis.length);
      String albumArtSorteada = disponiveis.removeAt(index);

      setState(() {
        _currentAlbumArtUrl = albumArtSorteada;
      });
    });
  }
}
