import 'package:flutter/material.dart';
import '../../widgets/app_drawer.dart';
import 'add_student_screen.dart';
import 'student_list_screen.dart';
import 'add_course_screen.dart';

class AdmissionDashboard extends StatelessWidget {
  const AdmissionDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // ← Page background color

      drawer: const AppDrawer(), // ← Side navigation drawer

      // --------------------------------------------------
      // APP BAR SECTION (Top of page)
      // --------------------------------------------------
      appBar: AppBar(
        backgroundColor: Colors.white, // ← AppBar background color
        elevation: 1,
        title: const Text(
          'Admissions Dashboard',           // ← Page title text
          style: TextStyle(
            color: Colors.black,            // ← Title text color
            fontWeight: FontWeight.bold,
            fontSize: 20,                   // ← Title font size
          ),
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black), // ← Drawer icon color
      ),

      // --------------------------------------------------
      // MAIN BODY
      // --------------------------------------------------
      body: Padding(
        padding: const EdgeInsets.all(20), // ← Outer page padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SUBTITLE / DESCRIPTION
            const Text(
              'Register new students and manage admissions',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // --------------------------------------------------
            // TOP BUTTONS (Register Student + Student List)
            // --------------------------------------------------
            Row(
              children: [
                // ⭐ Button 1 – Register Student
                _buildTabButton(
                  context,
                  title: 'Register Student',       // ← Button text
                  icon: Icons.person_add_alt_1,    // ← Button icon (changeable)
                  color: Colors.blueAccent,        // ← Button text/icon color
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddStudentScreen(),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // ⭐ Button 2 – Student List
                _buildTabButton(
                  context,
                  title: 'Student List',          // ← Button text
                  icon: Icons.list_alt,           // ← Button icon
                  color: Colors.black87,          // ← Button color
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentListScreen(),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // --------------------------------------------------
            // DASHBOARD CARDS (3 cards → Register | Student List | Add Course)
            // --------------------------------------------------
            Expanded(
              child: GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 700 ? 3 : 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,

                children: [
                  // CARD 1 – Register Student
                  _buildDashboardCard(
                    icon: Icons.person_add_alt_1,      // ← Icon on card
                    title: 'Register Student',         // ← Card title
                    subtitle: 'Add a new student to the system',
                    color: Colors.blueAccent,          // ← Icon & circle color
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddStudentScreen(),
                      ),
                    ),
                  ),

                  // CARD 2 – Student List
                  _buildDashboardCard(
                    icon: Icons.list_alt,
                    title: 'Student List',
                    subtitle: 'View all registered students',
                    color: Colors.green,               // ← Change card color here
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StudentListScreen(),
                      ),
                    ),
                  ),

                  // CARD 3 – Add Course
                  _buildDashboardCard(
                    icon: Icons.school,
                    title: 'Add Course',
                    subtitle: 'Create and manage courses',
                    color: Colors.orange,              // ← Change card color here
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddCourseScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // TOP BUTTON WIDGET (Rounded Tab Buttons)
  // ======================================================
  // You can modify:
  // - Background color
  // - Icon color
  // - Text color
  // - Size & padding
  // - Tap animation (InkWell controls it)
  Widget _buildTabButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,        // ← Icon & text color for the button
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,                        // ← What happens when tapped
        borderRadius: BorderRadius.circular(30), // ← Rounded button
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10), // ← Button height
          decoration: BoxDecoration(
            color: Colors.white,              // ← Button background color
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.grey.shade300), // ← Border color
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: color,                 // ← Icon color
                size: 20,                     // ← Icon size
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: color,               // ← Text color
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ======================================================
  // DASHBOARD CARD WIDGET (Big Square Buttons)
  // ======================================================
  // Editable parts:
  // - Card elevation & shadow
  // - Icon & circle color
  // - Text styles
  // - Card size (padding)
  // - On tap navigation
  Widget _buildDashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,        // ← Icon theme color
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,                              // ← What happens when tapped
      borderRadius: BorderRadius.circular(20),
      child: Card(
        elevation: 2,                             // ← Shadow intensity
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // ← Rounded card edges
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),        // ← Card inner padding
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ---------- ICON IN CIRCLE ----------
              CircleAvatar(
                radius: 28,                          // ← Icon background circle size
                backgroundColor: color.withOpacity(0.1), // ← Circle color
                child: Icon(
                  icon,
                  color: color,                     // ← Icon color
                  size: 32,                         // ← Icon size
                ),
              ),

              const SizedBox(height: 14),

              // ---------- MAIN CARD TEXT ----------
              Text(
                title,                               // ← Card title
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,                      // ← Title size
                ),
              ),

              const SizedBox(height: 6),

              Text(
                subtitle,                            // ← Card subtitle
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
