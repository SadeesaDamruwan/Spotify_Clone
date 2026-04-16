import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Remove SharedPreferences if you no longer want to track "First Time"
import 'package:spotifyclone/Screens/home_screen.dart';
import 'package:spotifyclone/Account//login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Spotify Clone',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      // Set the AuthWrapper as the home so it can decide where to go
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // This listens to Firebase's login state
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. Show a loading spinner while checking the connection
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: Colors.green)),
          );
        }

        // 2. If the user is already logged in, take them to the Home Screen
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // 3. If NOT logged in, go straight to the Login/Sign-Up Screen
        // (You can change this to your specific SignUpScreen if they are separate files)
        return const LoginScreen();
      },
    );
  }
}