import 'package:flutter/material.dart';
import 'audio_player_screen.dart'; // Imports your new player screen
import 'package:spotifyclone/services/recommendation_engine.dart';

class PlaylistScreen extends StatelessWidget {
  final String playlistTitle;

  const PlaylistScreen({Key? key, required this.playlistTitle}) : super(key: key);

  // 1. Run the Recommendation Algorithm
  List<Song> _getRecommendedSongs() {
    final engine = RecommendationEngine();

    // A mock database of songs (In the future, this comes from Firebase)
    List<Song> allSongsInDatabase = [
      Song(title: "Blinding Lights", artist: "The Weeknd", genre: "Pop"),
      Song(title: "God's Plan", artist: "Drake", genre: "HipHop"),
      Song(title: "Hotel California", artist: "Eagles", genre: "Rock"),
      Song(title: "Save Your Tears", artist: "The Weeknd", genre: "Pop"),
      Song(title: "Shape of You", artist: "Ed Sheeran", genre: "Pop"),
      Song(title: "In My Feelings", artist: "Drake", genre: "HipHop"),
      Song(title: "Starboy", artist: "The Weeknd", genre: "Pop"),
      Song(title: "Bohemian Rhapsody", artist: "Queen", genre: "Rock"),
      Song(title: "Levitating", artist: "Dua Lipa", genre: "Pop"),
      Song(title: "Sicko Mode", artist: "Travis Scott", genre: "HipHop"),
    ];

    // Let the algorithm sort and return the best ones!
    return engine.getRecommendations(allSongsInDatabase);
  }

  @override
  Widget build(BuildContext context) {
    // Generate the personalized list the moment the screen loads
    final songs = _getRecommendedSongs();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: CustomScrollView(
        slivers: [
          // --- THE EXPANDING ALBUM ART HEADER ---
          SliverAppBar(
            backgroundColor: const Color(0xFF121212),
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                playlistTitle,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.primaries[playlistTitle.hashCode % Colors.primaries.length].withOpacity(0.8),
                      const Color(0xFF121212),
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(Icons.music_note, size: 100, color: Colors.white.withOpacity(0.5)),
                ),
              ),
            ),
          ),

          // --- THE PLAY BUTTON ROW ---
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Personalized for you', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      SizedBox(height: 4),
                      Text('Powered by AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  FloatingActionButton(
                    backgroundColor: const Color(0xFF1DB954),
                    onPressed: () {},
                    child: const Icon(Icons.play_arrow, color: Colors.black, size: 32),
                  ),
                ],
              ),
            ),
          ),

          // --- THE LIST OF SONGS ---
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                final song = songs[index];

                // Generating a fake duration time just to make the UI look complete
                final mockDuration = "3:${(song.title.length * 7 % 60).toString().padLeft(2, '0')}";

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: const Icon(Icons.music_note, color: Colors.grey),

                  // Now using actual Object data (song.title) instead of a map
                  title: Text(song.title, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(song.artist, style: const TextStyle(color: Colors.grey)),
                  trailing: Text(mockDuration, style: const TextStyle(color: Colors.grey, fontSize: 12)),

                  onTap: () {
                    // 2. Open the Audio Player Screen when tapped!
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AudioPlayerScreen(song: song),
                      ),
                    );
                  },
                );
              },
              childCount: songs.length, // Uses the exact length of the recommended list
            ),
          ),
        ],
      ),
    );
  }
}