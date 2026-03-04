import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // ----------------------------------------------------------
  // Authentication service for registering a new user
  // ----------------------------------------------------------
  final AuthService _auth = AuthService();

  // ----------------------------------------------------------
  // Text controllers for collecting user input
  // ----------------------------------------------------------
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  // Default selected role → User chooses between Finance/Admission worker
  String _selectedRole = 'admission';

  // Shows loading spinner when API is running
  bool _isLoading = false;

  // ----------------------------------------------------------
  // SIGNUP FUNCTION — handles validation + calling AuthService
  // ----------------------------------------------------------
  Future<void> _handleSignup() async {
    final email = _email.text.trim();
    final password = _password.text.trim();
    final name = _name.text.trim();

    // Validation
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Register user with email, pass & role
      await _auth.register(
        email: email,
        password: password,
        role: _selectedRole,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signup successful!')),
      );

      // Navigate to login screen after signup
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ----------------------------------------------------------
  // ROLE DESCRIPTION UI TEXT BELOW DROPDOWN
  // ----------------------------------------------------------
  String get roleDescription {
    switch (_selectedRole) {
      case 'admission':
        return 'Can register students and manage admissions';
      case 'finance':
        return 'Can manage student fees and payments';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background color for whole page
      backgroundColor: const Color(0xFFF3F4F6),

      body: Center(
        child: SingleChildScrollView(
          child: Container(
            // Main form card width
            width: 420,
            padding: const EdgeInsets.all(32),

            // ----------------------------------------------------------
            // WHITE CARD STYLING (background, radius, shadow)
            // ----------------------------------------------------------
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),

            // ----------------------------------------------------------
            // INNER CONTENT OF SIGNUP FORM
            // ----------------------------------------------------------
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ------------------------------------------------------
                // LOGO (You can change icon, size, color)
                // ------------------------------------------------------
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: Color(0xFF2563EB),
                  child: Icon(Icons.school, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 20),

                // TITLE TEXT
                const Text(
                  'University Management System',
                  style: TextStyle(
                    fontSize: 20,           // Change font size
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // SUBTITLE
                const Text(
                  'Create a new account',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 28),

                // ------------------------------------------------------
                // FULL NAME FIELD (icon, fill color, hint)
                // ------------------------------------------------------
                TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'John Doe',
                    prefixIcon: const Icon(Icons.person_outline),
                    filled: true,                       // background enabled
                    fillColor: const Color(0xFFF9FAFB), // bg color
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8), // change radius
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ------------------------------------------------------
                // EMAIL FIELD
                // ------------------------------------------------------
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

                // ------------------------------------------------------
                // PASSWORD FIELD (hidden text)
                // ------------------------------------------------------
                TextField(
                  controller: _password,
                  obscureText: true, // Hide password
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: '********',
                    prefixIcon: const Icon(Icons.lock_outline),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ------------------------------------------------------
                // ROLE DROPDOWN (Admission or Finance)
                // ------------------------------------------------------
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Select Your Role',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'admission',
                      child: Text('Admission Worker'),
                    ),
                    DropdownMenuItem(
                      value: 'finance',
                      child: Text('Finance Worker'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedRole = value);
                  },
                ),

                const SizedBox(height: 8),

                // SMALL ROLE DESCRIPTION TEXT
                Text(
                  roleDescription,
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------------
                // SIGN UP BUTTON (Width, Height, Color editable)
                // ------------------------------------------------------
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSignup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black, // Button color
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8), // Radius
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 16,       // Change text size
                              color: Colors.white, // Text color
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // ------------------------------------------------------
                // LOGIN LINK → Navigate back to login screen
                // ------------------------------------------------------
                GestureDetector(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: const Text(
                    'Already have an account? Sign in',
                    style: TextStyle(
                      color: Colors.blueAccent,               // Link color
                      decoration: TextDecoration.underline,   // Underline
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
