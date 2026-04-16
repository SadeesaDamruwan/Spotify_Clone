import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class YoutubeSongDetails {
  final String audioUrl;
  final String thumbnailUrl;
  YoutubeSongDetails({required this.audioUrl, required this.thumbnailUrl});
}

class MusicService {
  final YoutubeExplode _yt = YoutubeExplode();

  Future<YoutubeSongDetails?> getSongDetails(String searchQuery) async {
    try {
      // Search for "topic" version to bypass DRM locks on official music videos
      final results = await _yt.search.search("$searchQuery topic audio");
      if (results.isEmpty) return null;

      for (var video in results.whereType<Video>().take(3)) {
        try {
          await Future.delayed(const Duration(milliseconds: 200));
          final manifest = await _yt.videos.streamsClient.getManifest(video.id);

          // Filter for standard bitrates (<= 128kbps) to avoid signature ciphers
          final audioInfo = manifest.audioOnly.firstWhere(
                (info) => info.bitrate.bitsPerSecond <= 130000,
            orElse: () => manifest.audioOnly.withHighestBitrate(),
          );

          return YoutubeSongDetails(
            audioUrl: audioInfo.url.toString(),
            thumbnailUrl: video.thumbnails.highResUrl,
          );
        } catch (e) {
          debugPrint("Video ${video.id} failed, trying next...");
          continue;
        }
      }
      return null;
    } catch (e) {
      debugPrint("Search error: $e");
      return null;
    }
  }

  Future<String> fetchLyrics(String artist, String title) async {
    try {
      final url = Uri.parse('https://api.lyrics.ovh/v1/${Uri.encodeComponent(artist)}/${Uri.encodeComponent(title)}');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body)['lyrics'] ?? "Lyrics not available.";
      }
      return "Lyrics not found.";
    } catch (e) {
      return "Lyrics unavailable.";
    }
  }

  void dispose() => _yt.close();
}