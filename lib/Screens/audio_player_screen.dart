import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:spotifyclone/services/music_service.dart';
import 'package:spotifyclone/services/recommendation_engine.dart';

class AudioPlayerScreen extends StatefulWidget {
  final Song song;
  const AudioPlayerScreen({Key? key, required this.song}) : super(key: key);

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();
  final MusicService _service = MusicService();
  String? _img;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    try {
      final details = await _service.getSongDetails("${widget.song.title} ${widget.song.artist}");

      if (details != null && details.audioUrl.isNotEmpty) {
        // 1. Define a Real Browser User Agent
        const userAgent = 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';

        // 2. Wrap the URL in a Lock-Tight AudioSource with Headers
        final audioSource = AudioSource.uri(
          Uri.parse(details.audioUrl),
          headers: {'User-Agent': userAgent}, // This is the magic "Human" flag
        );

        await _player.setAudioSource(audioSource);
        _player.play();

        if (mounted) {
          setState(() {
            _img = details.thumbnailUrl;
            _loading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Playback Error: $e");
      // If it fails, show a snackbar so you know it's a network block
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("YouTube blocked this stream. Try a different song.")),
        );
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _service.dispose();
    super.dispose();
  }

  // Helper to format time (e.g. 0:30)
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // --- ALBUM ART ---
            if (_img != null)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(_img!, height: 320, width: 320, fit: BoxFit.cover),
                ),
              ),
            const SizedBox(height: 40),

            // --- TITLE & ARTIST ---
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.song.title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  Text(widget.song.artist, style: const TextStyle(color: Colors.grey, fontSize: 18)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- PROGRESS BAR (SLIDER) ---
            StreamBuilder<Duration>(
              stream: _player.positionStream,
              builder: (context, snapshot) {
                final position = snapshot.data ?? Duration.zero;
                final total = _player.duration ?? Duration.zero;
                return Column(
                  children: [
                    Slider(
                      activeColor: Colors.white,
                      inactiveColor: Colors.grey[800],
                      value: position.inMilliseconds.toDouble(),
                      max: total.inMilliseconds.toDouble() > 0 ? total.inMilliseconds.toDouble() : 1.0,
                      onChanged: (value) {
                        _player.seek(Duration(milliseconds: value.toInt()));
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatDuration(position), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          Text(_formatDuration(total), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),

            // --- PLAYBACK CONTROLS ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(icon: const Icon(Icons.skip_previous, size: 40, color: Colors.white), onPressed: () {}),
                const SizedBox(width: 20),
                StreamBuilder<PlayerState>(
                  stream: _player.playerStateStream,
                  builder: (context, snapshot) {
                    final playerState = snapshot.data;
                    final playing = playerState?.playing;
                    if (playing != true) {
                      return IconButton(
                        icon: const Icon(Icons.play_circle_filled, size: 80, color: Colors.white),
                        onPressed: _player.play,
                      );
                    } else {
                      // FIXED: Changed from pause_circle_fill to pause_circle_filled
                      return IconButton(
                        icon: const Icon(Icons.pause_circle_filled, size: 80, color: Colors.white),
                        onPressed: _player.pause,
                      );
                    }
                  },
                ),
                const SizedBox(width: 20),
                IconButton(icon: const Icon(Icons.skip_next, size: 40, color: Colors.white), onPressed: () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }
}