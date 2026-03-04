import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'signup_screen.dart';
import 'home_screen.dart'; // Make sure this file exists

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Auth service — this connects to Firebase via your custom AuthService class
  final AuthService _auth = AuthService();

  // Controllers to read text from the input fields
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  // Controls the loading spinner on the login button
  bool _isLoading = false;

  // Function that handles login
  Future<void> _handleLogin() async {
    final email = _email.text.trim();
    final password = _password.text.trim();

    // Basic validation (checks if fields are empty)
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    // Show loading indicator
    setState(() => _isLoading = true);

    try {
      // Login using AuthService
      final user = await _auth.login(email: email, password: password);

      // Check if user or role is missing
      if (user == null || user['role'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid credentials or missing role')),
        );
        setState(() => _isLoading = false);
        return;
      }

      /// ✔ FIXED: role is now fetched correctly from the Map
      final String role = user['role'];

      if (!mounted) return;

      // Navigate to HomeScreen with the role
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(role: role)),
      );
    } catch (e) {
      // Displays the login error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login error: $e')),
      );
    } finally {
      // Hide loading indicator
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6), // Light grey page background (you can change it)
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 420, // Card width (change to make it wider/narrower)
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white, // Card background color
              borderRadius: BorderRadius.circular(12), // Rounded corners
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05), // Shadow color
                  blurRadius: 10, // Shadow softness
                  offset: const Offset(0, 4), // Shadow position
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ----------------------
                // 🔵 LOGO / ICON SECTION
                // ----------------------
                // You can EDIT:
                // - radius (size)
                // - backgroundColor
                // - icon type (Icons.school)
                // - icon color / size
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: Color(0xFF2563EB),
                  child: Icon(Icons.school, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 20),

                // ----------------------
                // 📝 TITLE TEXT
                // You can edit:
                // - fontSize
                // - fontWeight
                // - color
                // ----------------------
                const Text(
                  'University Management System',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                const Text(
                  'Sign in to your account',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 28),

                // ----------------------
                // ✉️ EMAIL TEXT FIELD
                // You can edit:
                // - hint text
                // - label text
                // - prefix icon
                // - background color
                // - border radius
                // ----------------------
                TextField(
                  controller: _email,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'you@university.edu',
                    prefixIcon: const Icon(Icons.email_outlined),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ----------------------
                // 🔒 PASSWORD TEXT FIELD
                // Editable parts:
                // - hide/show password toggle (you can add)
                // - prefix icon
                // - background color
                // - border radius
                // ----------------------
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ----------------------
                // ▶️ SIGN IN BUTTON
                // Editable parts:
                // - height
                // - width
                // - backgroundColor
                // - text style
                // - add hover effect (for web)
                // - make it rounded
                // - replace with custom image button
                // ----------------------
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black, // Button color
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8), // Rounded edges
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white) // Loading spinner
                        : const Text(
                            'Sign In',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                  ),
                ),
                const SizedBox(height: 20),

                // ----------------------
                // 🔗 SIGNUP LINK
                // Editable parts:
                // - text color
                // - underline on/off
                // - add icon
                // - change navigation animation
                // ----------------------
                GestureDetector(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SignupScreen()),
                  ),
                  child: const Text(
                    "Don't have an account? Sign up",
                    style: TextStyle(
                      color: Colors.blueAccent, // Link color
                      decoration: TextDecoration.underline, // Underline
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
