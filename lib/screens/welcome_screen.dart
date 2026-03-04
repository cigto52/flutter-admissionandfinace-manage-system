import 'package:flutter/material.dart';
import 'dart:math';

import 'login_screen.dart';
import 'signup_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {

  // -----------------------------------------------------------
  // ANIMATION CONTROLLERS
  // _fadeController → Controls fade-in of main UI
  // _floatController → Controls smooth floating background shapes
  // -----------------------------------------------------------
  late AnimationController _fadeController;
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();

    // ---------------------------------------------------------
    // Fade-in animation for logo + title + buttons
    // Duration = 2 seconds
    // ---------------------------------------------------------
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    // ---------------------------------------------------------
    // Floating animation for background circles
    // Duration = 6 seconds (slow smooth movement)
    // repeat(reverse: true) = moves up & down
    // ---------------------------------------------------------
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ⭐ Background color of welcome screen
      backgroundColor: const Color(0xFFEFF6FF),

      body: Stack(
        children: [
          // *********************************************************
          // ⭐ FLOATING ANIMATED BACKGROUND SHAPES
          // Shapes come from FloatingShapesPainter below
          // You can change size, color, or add more circles there
          // *********************************************************
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              return CustomPaint(
                painter: FloatingShapesPainter(_floatController.value),
                size: Size.infinite,
              );
            },
          ),

          // *********************************************************
          // ⭐ MAIN WELCOME CONTENT (Logo, Texts, Buttons)
          // Wrapped in FadeTransition for smooth fade-in effect
          // *********************************************************
          Center(
            child: FadeTransition(
              opacity: _fadeController, // Applies fade animation

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // -------------------------------------------------
                  // ⭐ APP LOGO CIRCLE
                  // - Change radius here
                  // - Change icon or image
                  // - Change background color
                  // -------------------------------------------------
                  CircleAvatar(
                    radius: 58,
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: const Icon(
                      Icons.school,  // Replace with your own logo icon/image
                      size: 50,
                      color: Colors.indigo,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // -------------------------------------------------
                  // ⭐ MAIN TITLE
                  // Change text, font, size, or color here
                  // -------------------------------------------------
                  const Text(
                    'University Management System',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: Colors.indigo,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Subtitle text
                  const Text(
                    'Manage Students • Finance • Admission',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // -------------------------------------------------
                  // ⭐ "GET STARTED" BUTTON → GOES TO LOGIN PAGE
                  // Editable properties:
                  // - Width, height
                  // - Button color (backgroundColor)
                  // - Text size & color
                  // - Border radius
                  // -------------------------------------------------
                  SizedBox(
                    width: 240,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo, // Button color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10), // Corner radius
                        ),
                        elevation: 3, // Shadow
                      ),
                      child: const Text(
                        'Get Started',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white, // Text color
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // -------------------------------------------------
                  // ⭐ SIGNUP LINK
                  // Tapping this sends user to SignupScreen()
                  // You can change color, font, underline
                  // -------------------------------------------------
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignupScreen()),
                      );
                    },
                    child: const Text(
                      "Don't have an account? Create one",
                      style: TextStyle(
                        color: Colors.blueAccent,      // Link color
                        fontSize: 15,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// *****************************************************************
// ⭐ CUSTOM PAINTER — DRAWS FLOATING CIRCLES IN BACKGROUND
// You can edit:
// - Number of circles
// - Size (radius)
// - Position
// - Color
// - Animation speed (via value * sin(...))
// *****************************************************************
class FloatingShapesPainter extends CustomPainter {
  final double value;
  FloatingShapesPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    // Circle color (change opacity / color here)
    final paint = Paint()..color = Colors.indigo.withOpacity(0.15);

    // Smooth floating offset controlled by animation value
    final double offset = sin(value * 2 * pi) * 12;

    // TOP-LEFT CIRCLE
    canvas.drawCircle(
      Offset(size.width * 0.2, size.height * 0.25 + offset),
      55, // Radius
      paint,
    );

    // BOTTOM-RIGHT CIRCLE
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.65 - offset),
      75,
      paint,
    );

    // TOP-MIDDLE CIRCLE
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.15 - offset),
      40,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
