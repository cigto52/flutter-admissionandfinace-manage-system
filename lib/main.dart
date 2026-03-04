import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// Providers
import 'providers/auth_provider.dart';

// Screens
import 'screens/welcome_screen.dart';
import 'screens/finance/finance_dashboard.dart';
import 'screens/admission/admission_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          Widget home;

          // Decide home screen based on login state & role
          if (!auth.isLoggedIn) {
            home = const WelcomeScreen();
          } else if (auth.role == 'finance') {
            home = const FinanceDashboard();
          } else if (auth.role == 'admission') {
            home = const AdmissionDashboard();
          } else {
            home = const Scaffold(
              body: Center(
                child: Text(
                  'Unknown role — contact admin',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            );
          }

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'University Management System',

            // -----------------------------------------
            // ROUTES (IMPORTANT FOR LOGOUT)
            // -----------------------------------------
            routes: {
              '/login': (context) => const WelcomeScreen(),
              '/finance': (context) => const FinanceDashboard(),
              '/admission': (context) => const AdmissionDashboard(),
            },

            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1565C0),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFF1F5F9),
              appBarTheme: const AppBarTheme(
                elevation: 0,
                backgroundColor: Color(0xFF1565C0),
                foregroundColor: Colors.white,
                titleTextStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
            ),

            // Automatically chooses dashboard or login
            home: home,
          );
        },
      ),
    );
  }
}
