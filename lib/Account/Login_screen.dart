import 'package:flutter/material.dart';
import 'package:spotifyclone/services/auth_service.dart';
import 'package:spotifyclone/Screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true; // Toggles between Login and Sign Up
  bool _isLoading = false;

  void _submit() async {
    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    dynamic result;

    if (_isLogin) {
      result = await _auth.signIn(email, password);
    } else {
      // Calls the method we fixed in AuthService
      result = await _auth.signUpWithEmail(email, password);
    }

    if (result == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Authentication Failed. Check your details.")),
      );
    }

    // Note: We don't need Navigator.push here because
    // AuthWrapper in main.dart will automatically switch to Home!
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.music_note, size: 80, color: Color(0xFF1DB954)),
            const SizedBox(height: 20),
            Text(
              _isLogin ? "Millions of songs.\nFree on Spotify." : "Join Spotify.\nStart listening.",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),

            // Email Field
            TextField(
              controller: _emailController,
              decoration: _inputDecoration("Email Address"),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),

            // Password Field
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: _inputDecoration("Password"),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1DB954),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: _isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : Text(_isLogin ? "LOG IN" : "CREATE ACCOUNT", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 16),

            // Google Sign In Button
            OutlinedButton.icon(
              onPressed: () async {
                setState(() => _isLoading = true);
                await _auth.signInWithGoogle();
                if (mounted) setState(() => _isLoading = false);
              },
              icon: const Icon(Icons.g_mobiledata, color: Colors.white, size: 30),
              label: const Text("CONTINUE WITH GOOGLE", style: TextStyle(color: Colors.white)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.grey),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),

            // Toggle Text
            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(
                _isLogin ? "Don't have an account? Sign up" : "Already have an account? Log in",
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF1DB954))),
    );
  }
}