// 1. The Blueprint for a Song
class Song {
  final String title;
  final String artist;
  final String genre;
  int recommendationScore; // Starts at 0, updated by the algorithm

  Song({
    required this.title,
    required this.artist,
    required this.genre,
    this.recommendationScore = 0,
  });
}

// 2. The Algorithm
class RecommendationEngine {
  // In a real app, you would pull these numbers from Firebase
  Map<String, int> userGenrePreferences = {'Pop': 15, 'Rock': 2, 'HipHop': 5};
  Map<String, int> userArtistPreferences = {'The Weeknd': 10, 'Drake': 4};

  List<Song> getRecommendations(List<Song> databaseSongs) {
    for (var song in databaseSongs) {
      int score = 0;

      // Add points if they like the genre (Weight: x2)
      if (userGenrePreferences.containsKey(song.genre)) {
        score += userGenrePreferences[song.genre]! * 2;
      }

      // Add points if they like the artist (Weight: x3)
      if (userArtistPreferences.containsKey(song.artist)) {
        score += userArtistPreferences[song.artist]! * 3;
      }

      song.recommendationScore = score;
    }

    // Sort the songs by the highest score and return the top 20
    databaseSongs.sort((a, b) => b.recommendationScore.compareTo(a.recommendationScore));
    return databaseSongs.take(20).toList();
  }
}