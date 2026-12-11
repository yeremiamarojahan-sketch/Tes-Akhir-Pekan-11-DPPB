import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../models/video_panduan.dart';

class VideoPanduanPage extends StatefulWidget {
  @override
  State<VideoPanduanPage> createState() => _VideoPanduanPageState();
}

class _VideoPanduanPageState extends State<VideoPanduanPage> {
  VideoPlayerController? videoController;
  YoutubePlayerController? youtubeController;

  bool isReady = false;
  bool isYoutube = false;
  bool isYoutubePlaying = false;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    if (daftarVideoPanduan.isNotEmpty) {
      loadVideo(daftarVideoPanduan[selectedIndex]);
    }
  }

  bool cekLinkYoutube(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  Future<void> selectVideo(int index) async {
    setState(() {
      selectedIndex = index;
    });
    await loadVideo(daftarVideoPanduan[index]);
  }

  Future<void> loadVideo(VideoPanduan video) async {
    setState(() {
      isReady = false;
      isYoutube = cekLinkYoutube(video.sumber);
      isYoutubePlaying = false;
    });

    await videoController?.dispose();
    videoController = null;
    await youtubeController?.close();
    youtubeController = null;

    if (isYoutube) {
      String videoId =
          YoutubePlayerController.convertUrlToId(video.sumber) ?? '';
      youtubeController = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
        ),
      );
      if (mounted) {
        setState(() {
          isReady = true;
        });
      }
      return;
    }

    if (video.isStreaming) {
      videoController = VideoPlayerController.networkUrl(
        Uri.parse(video.sumber),
      );
    } else {
      videoController = VideoPlayerController.asset(video.sumber);
    }

    videoController?.initialize().then((_) {
      if (mounted) {
        setState(() {
          isReady = true;
        });
      }
    });
  }

  @override
  void dispose() {
    videoController?.dispose();
    youtubeController?.close();
    super.dispose();
  }

  Widget buildVideoPlayer() {
    if (isYoutube && youtubeController != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: YoutubePlayer(
          controller: youtubeController!,
          aspectRatio: 16 / 9,
        ),
      );
    }

    if (!isReady || videoController == null) {
      return SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: AspectRatio(
        aspectRatio: videoController!.value.aspectRatio,
        child: VideoPlayer(videoController!),
      ),
    );
  }

  Widget buildBufferingIndicator() {
    if (isYoutube) return SizedBox.shrink();
    if (videoController?.value.isBuffering ?? false) {
      return Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('Memuat streaming video panduan...'),
      );
    }
    return SizedBox.shrink();
  }

  Widget buildVideoProgress() {
    if (isYoutube || !isReady || videoController == null) {
      return SizedBox.shrink();
    }
    return VideoProgressIndicator(
      videoController!,
      allowScrubbing: true,
    );
  }

  Future<void> togglePlayPause() async {
    if (!isReady) return;

    if (isYoutube && youtubeController != null) {
      if (isYoutubePlaying) {
        await youtubeController!.pauseVideo();
      } else {
        await youtubeController!.playVideo();
      }
      setState(() {
        isYoutubePlaying = !isYoutubePlaying;
      });
      return;
    }

    if (videoController == null) return;
    setState(() {
      if (videoController!.value.isPlaying) {
        videoController!.pause();
      } else {
        videoController!.play();
      }
    });
  }

  Future<void> seekSeconds(int offsetSeconds) async {
    if (!isReady) return;

    if (isYoutube && youtubeController != null) {
      double posisiSekarang = await youtubeController!.currentTime;
      double target = posisiSekarang + offsetSeconds;
      if (target < 0) target = 0;
      await youtubeController!.seekTo(seconds: target, allowSeekAhead: true);
      return;
    }

    if (videoController == null) return;
    Duration currentPosition = videoController!.value.position;
    Duration targetPosition = currentPosition + Duration(seconds: offsetSeconds);
    if (targetPosition < Duration.zero) targetPosition = Duration.zero;
    if (targetPosition > videoController!.value.duration) {
      targetPosition = videoController!.value.duration;
    }
    await videoController!.seekTo(targetPosition);
  }

  @override
  Widget build(BuildContext context) {
    VideoPanduan? activeVideo = daftarVideoPanduan.isNotEmpty
        ? daftarVideoPanduan[selectedIndex]
        : null;
    bool isVideoPlaying = isYoutube
        ? isYoutubePlaying
        : (isReady && (videoController?.value.isPlaying ?? false));

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildVideoPlayer(),
                  buildBufferingIndicator(),
                  SizedBox(height: 10),
                  buildVideoProgress(),
                  SizedBox(height: 10),
                  Text(
                    activeVideo?.judul ?? 'Belum ada video',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    activeVideo?.keterangan ?? '',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => seekSeconds(-5),
                        icon: Icon(Icons.replay_5),
                        label: Text('-5s'),
                      ),
                      SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: togglePlayPause,
                        icon: Icon(isVideoPlaying ? Icons.pause : Icons.play_arrow),
                        label: Text(isVideoPlaying ? 'Pause' : 'Play'),
                      ),
                      SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: () => seekSeconds(5),
                        icon: Icon(Icons.forward_5),
                        label: Text('+5s'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Daftar Video Panduan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: daftarVideoPanduan.length,
              itemBuilder: (context, index) {
                VideoPanduan item = daftarVideoPanduan[index];
                bool aktif = index == selectedIndex;
                return Card(
                  margin: EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Container(
                      width: 64,
                      height: 44,
                      decoration: BoxDecoration(
                        color: aktif ? Color(0xFF004B8D) : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.play_arrow,
                        color: aktif ? Colors.white : Colors.black54,
                      ),
                    ),
                    title: Text(
                      item.judul,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(item.keterangan),
                    selected: aktif,
                    onTap: () => selectVideo(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}