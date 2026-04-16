import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import '../services/auth_service.dart'; // Import your auth service

class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthService _authService = AuthService();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false, // Allows the column to align to the bottom
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end, // Pushes everything to the bottom
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Spotify Logo
                    Image.asset(
                      'assets/spotify_logo.png',
                      width: 50,
                      height: 50,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Millions of songs.\nFree on Spotify.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Primary Sign Up Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const SignupScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1DB954),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Sign up free',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Google Login Button
                    _buildOutlinedButton(
                      icon: Icons.g_mobiledata,
                      text: 'Continue with Google',
                      onPressed: () async {
                        final user = await _authService.signInWithGoogle();
                        if (user != null) {
                          // Navigate to Home or handle success
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // Facebook Login Button (Replaced Apple)
                    _buildOutlinedButton(
                      icon: Icons.facebook,
                      text: 'Continue with Facebook',
                      onPressed: () {
                        // TODO: Implement Facebook Login logic
                      },
                      iconColor: Colors.blueAccent, // Optional: Facebook brand color
                    ),
                    const SizedBox(height: 12),

                    // Log in Text Button
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                      child: const Text(
                        'Log in',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutlinedButton({
    required IconData icon,
    required String text,
    required VoidCallback onPressed,
    Color iconColor = Colors.white,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: iconColor, size: 28),
        label: Text(
          text,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: const BorderSide(color: Colors.grey, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}