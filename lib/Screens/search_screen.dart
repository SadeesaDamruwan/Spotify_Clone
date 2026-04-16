import 'package:flutter/material.dart';
import 'package:spotifyclone/services/recommendation_engine.dart';
import 'package:spotifyclone/Screens/audio_player_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Song> _results = [];

  // Mock Database - In reality, fetch this from Firebase
  final List<Song> _db = [
    Song(title: "Blinding Lights", artist: "The Weeknd", genre: "Pop"),
    Song(title: "God's Plan", artist: "Drake", genre: "HipHop"),
    Song(title: "Stay", artist: "The Kid LAROI", genre: "Pop"),
    Song(title: "NCS Music", artist: "NoCopyrightSounds", genre: "Electronic"),
  ];

  void _search(String query) {
    setState(() {
      _results = query.isEmpty
          ? []
          : _db.where((s) => s.title.toLowerCase().contains(query.toLowerCase()) ||
          s.artist.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _controller,
                onChanged: _search,
                style: const TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  fillColor: Colors.white, filled: true,
                  hintText: "Search for songs or artists",
                  prefixIcon: const Icon(Icons.search, color: Colors.black),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _results.length,
                itemBuilder: (context, i) => ListTile(
                  title: Text(_results[i].title, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(_results[i].artist, style: const TextStyle(color: Colors.grey)),
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (context) => AudioPlayerScreen(song: _results[i])
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}