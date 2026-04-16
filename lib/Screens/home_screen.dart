import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:spotifyclone/services/auth_service.dart'; // Import Service
import 'package:spotifyclone/Screens/search_screen.dart';
import 'package:spotifyclone/Screens/playlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final AuthService _authService = AuthService(); // Initialize Service

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      _buildHomeBody(),
      const SearchScreen(),
      const Center(child: Text("Library", style: TextStyle(color: Colors.white))),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.library_music), label: 'Library'),
        ],
      ),
    );
  }

  Widget _buildHomeBody() {
    final user = _authService.currentUser;
    final String name = user?.email?.split('@')[0] ?? "User";

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: const Color(0xFF121212),
            floating: true,
            title: Text('Good evening, $name',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            actions: [
              // --- LOGOUT BUTTON ---
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () async {
                  await _authService.signOut();
                },
              ),
              IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
            ],
          ),
          // Your existing Grid and Horizontal sections go here...
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Your Playlists",
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildTopGridItem("Liked Songs"),
                  _buildTopGridItem("Daily Mix 1"),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTopGridItem(String title) {
    return ListTile(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (context) => PlaylistScreen(playlistTitle: title))),
      leading: Container(width: 50, height: 50, color: Colors.blueGrey,
          child: const Icon(Icons.music_note, color: Colors.white)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
    );
  }
}