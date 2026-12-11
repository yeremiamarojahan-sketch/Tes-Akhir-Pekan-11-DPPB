import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/halte_transjakarta.dart';

class AudioHaltePage extends StatefulWidget {
  @override
  State<AudioHaltePage> createState() => _AudioHaltePageState();
}

class _AudioHaltePageState extends State<AudioHaltePage> {
  final AudioPlayer audioPlayer = AudioPlayer();

  bool isPlaying = false;
  bool isMuted = false;
  Duration totalDuration = Duration.zero;
  Duration currentPosition = Duration.zero;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    audioPlayer.onDurationChanged.listen((durasi) {
      safeSetState(() {
        totalDuration = durasi;
      });
    });

    audioPlayer.onPositionChanged.listen((posisi) {
      safeSetState(() {
        currentPosition = posisi;
      });
    });

    audioPlayer.onPlayerComplete.listen((event) {
      safeSetState(() {
        isPlaying = false;
        currentPosition = Duration.zero;
      });
    });
  }

  void safeSetState(VoidCallback aksi) {
    if (mounted) {
      setState(aksi);
    }
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }

  Future<void> playPengumuman(String pathAudio) async {
    await audioPlayer.play(AssetSource(pathAudio));
    setState(() {
      isPlaying = true;
    });
  }

  Future<void> pausePengumuman() async {
    await audioPlayer.pause();
    setState(() {
      isPlaying = false;
    });
  }

  Future<void> stopPengumuman() async {
    await audioPlayer.stop();
    setState(() {
      isPlaying = false;
      currentPosition = Duration.zero;
    });
  }

  Future<void> toggleMute() async {
    if (isMuted) {
      await audioPlayer.setVolume(1.0);
    } else {
      await audioPlayer.setVolume(0.0);
    }
    setState(() {
      isMuted = !isMuted;
    });
  }

  String formatDuration(Duration d) {
    String menit = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String detik = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$menit:$detik';
  }

  @override
  Widget build(BuildContext context) {
    HalteTransjakarta activeHalte = daftarHalteTransjakarta[selectedIndex];
    double maksDetik = totalDuration.inSeconds.toDouble();
    double posisiDetik = currentPosition.inSeconds.toDouble();
    if (posisiDetik > maksDetik) posisiDetik = maksDetik;

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pengumuman Kedatangan Halte (Koridor 1)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: daftarHalteTransjakarta.length,
              itemBuilder: (context, index) {
                HalteTransjakarta item = daftarHalteTransjakarta[index];
                bool aktif = index == selectedIndex;
                return Card(
                  color: aktif ? Color(0xFFE6F0FA) : Colors.white,
                  child: ListTile(
                    leading: Icon(
                      Icons.directions_bus,
                      color: aktif ? Color(0xFF004B8D) : Colors.grey,
                    ),
                    title: Text(
                      item.namaHalte,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(item.koridor),
                    selected: aktif,
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                      playPengumuman(item.pathAudio);
                    },
                  ),
                );
              },
            ),
          ),
          Card(
            elevation: 3,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    activeHalte.namaHalte,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${formatDuration(currentPosition)} / ${formatDuration(totalDuration)}',
                  ),
                  Slider(
                    min: 0,
                    max: maksDetik > 0 ? maksDetik : 1,
                    value: posisiDetik,
                    onChanged: (nilaiBaru) async {
                      await audioPlayer.seek(Duration(seconds: nilaiBaru.toInt()));
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          if (isPlaying) {
                            pausePengumuman();
                          } else {
                            playPengumuman(activeHalte.pathAudio);
                          }
                        },
                        icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                        label: Text(isPlaying ? 'Pause' : 'Play'),
                      ),
                      SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: stopPengumuman,
                        icon: Icon(Icons.stop),
                        label: Text('Stop'),
                      ),
                      SizedBox(width: 8),
                      IconButton(
                        onPressed: toggleMute,
                        icon: Icon(isMuted ? Icons.volume_off : Icons.volume_up),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}