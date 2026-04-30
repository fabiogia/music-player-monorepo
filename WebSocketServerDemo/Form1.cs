using Fleck;
using AudioSwitcher.AudioApi.CoreAudio;
using WindowsInput;
using WindowsInput.Native;
using System.Collections.Generic; // Necessário para List
using Windows.Media.Control;
using System.Runtime.InteropServices.WindowsRuntime; // Importante para tarefas assíncronas do WinRT
using Windows.Media; // Adicione este para reconhecer a enumeração PlaybackStatus

namespace WebSocketServerDemo
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        // Lista para armazenar todos os celulares conectados
        List<IWebSocketConnection> allSockets = [];
        CoreAudioController controller;
        CoreAudioDevice? defaultPlaybackDevice;

        private void Form1_Load(object sender, EventArgs e)
        {
            var server = new WebSocketServer("ws://0.0.0.0:8181");
            var simulator = new InputSimulator();

            // Inicializa o controlador de áudio
            controller = new CoreAudioController();
            defaultPlaybackDevice = controller.DefaultPlaybackDevice;

            server.Start(socket => {
                socket.OnOpen = () => {
                    Console.WriteLine("Celular conectado!");
                    allSockets.Add(socket);
                };

                socket.OnClose = () => {
                    Console.WriteLine("Celular desconectado.");
                    allSockets.Remove(socket);
                };

                socket.OnMessage = async message =>
                {
                    // Executa o comando enviado pelo Flutter
                    ProcessCommand(message, simulator, socket);

                    // Obtém o volume atual com segurança
                    // O AudioSwitcher lida internamente com os problemas de interface COM
                    //int currentVolume = (int)defaultPlaybackDevice.Volume;
                    //bool isPlaying = await IsMusicPlaying();

                    foreach (var s in allSockets.ToList()) // .ToList() evita erro se a lista mudar durante o loop
                    {
                        // s.Send($"{{\"playing\": {isPlaying.ToString().ToLower()}, \"volume\": {currentVolume}}}");
                        SendMediaStatus(s);
                    }
                };
            });


            // Exemplo de loop de atualização (opcional)
            Task.Run(async () => {
                while (true)
                {
                    int currentVolume = (int)controller.DefaultPlaybackDevice.Volume;
                    bool isPlaying = await IsMusicPlaying();

                    // Envia para todos os clientes conectados
                    foreach (var s in allSockets)
                    {
                        SendMediaStatus(s);
                        //s.Send($"{{\"playing\": {isPlaying.ToString().ToLower()}, \"volume\": {currentVolume}}}");
                    }
                    await Task.Delay(1000);
                }
            });
        }

        private void ProcessCommand(string message, InputSimulator simulator,
            Fleck.IWebSocketConnection socket)
        {

            //textBox1.Text = message;
            switch (message)
            {
                // Controles de Reprodução
                case "MEDIA_PLAY_PAUSE":
                    simulator.Keyboard.KeyPress(VirtualKeyCode.MEDIA_PLAY_PAUSE);

                    SendMediaStatus(socket);
                    break;
                case "MEDIA_NEXT":
                    simulator.Keyboard.KeyPress(VirtualKeyCode.MEDIA_NEXT_TRACK);
                    break;
                case "MEDIA_PREV":
                    simulator.Keyboard.KeyPress(VirtualKeyCode.MEDIA_PREV_TRACK);
                    break;

                // Controles de Volume
                case "VOLUME_UP":
                    simulator.Keyboard.KeyPress(VirtualKeyCode.VOLUME_UP);
                    break;
                case "VOLUME_DOWN":
                    simulator.Keyboard.KeyPress(VirtualKeyCode.VOLUME_DOWN);
                    break;
                case "VOLUME_MUTE":
                    simulator.Keyboard.KeyPress(VirtualKeyCode.VOLUME_MUTE);
                    break;
            }
        }

        async Task<bool> IsMusicPlaying()
        {
            var manager = await GlobalSystemMediaTransportControlsSessionManager.RequestAsync();
            var session = manager.GetCurrentSession();

            if (session != null)
            {
                var playbackInfo = session.GetPlaybackInfo();
                // O status reside em Windows.Media, não em Windows.Media.Control
                return playbackInfo.PlaybackStatus == GlobalSystemMediaTransportControlsSessionPlaybackStatus.Playing;
                    // Windows.Media.Control.GlobalSystemMediaTransportControlsPlaybackStatus.Playing;
            }
            return false;
        }

        async Task SendMediaStatus(IWebSocketConnection socket)
        {
            var manager = await GlobalSystemMediaTransportControlsSessionManager.RequestAsync();
            var session = manager.GetCurrentSession();

            if (session != null)
            {
                var properties = await session.TryGetMediaPropertiesAsync();
                var playback = session.GetPlaybackInfo();
                int currentVolume = (int)(defaultPlaybackDevice?.Volume ?? 0);


                bool isPlaying = playback.PlaybackStatus == GlobalSystemMediaTransportControlsSessionPlaybackStatus.Playing;
                string title = properties.Title ?? "Desconhecido";
                string artist = properties.Artist ?? "Desconhecido";

                // Envia um JSON completo para o Flutter
                socket.Send($"{{\"playing\": {isPlaying.ToString().ToLower()}, \"title\": \"{title}\", \"artist\": \"{artist}\", \"volume\": {currentVolume}}}");

            }
        }

    }
}
