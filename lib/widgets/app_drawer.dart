import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../screens/admission/admission_dashboard.dart';
import '../screens/finance/finance_dashboard.dart';
import '../screens/login_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final service = AuthService();

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF1565C0)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Display the profile image from assets
                CircleAvatar(
                  radius: 30,
                  // Use AssetImage to load the image from assets/profile.jpg
                  backgroundImage: const AssetImage('assets/profile.jpg'),
                  // Use a white background color as a safe fallback
                  backgroundColor: Colors.white, 
                ),
                const SizedBox(height: 10),
                Text(
                  auth.user?.email ?? 'User',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  'Role: ${auth.role ?? ''}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              // Close the drawer
              Navigator.pop(context); 

              // Navigate to the correct dashboard based on role
              if (auth.role == 'admission') {
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => const AdmissionDashboard()));
              } else if (auth.role == 'finance') {
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => const FinanceDashboard()));
              } else {
                // Handle unknown/default case if necessary
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              await service.logout();
              if (context.mounted) {
                // Navigate to LoginScreen and remove all previous routes
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}