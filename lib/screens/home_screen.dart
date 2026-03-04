import 'package:flutter/material.dart';
import 'finance/finance_dashboard.dart';
import 'admission/admission_dashboard.dart';

class HomeScreen extends StatelessWidget {
  final String role;
  const HomeScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    if (role == 'finance') {
      return const FinanceDashboard();
    } else if (role == 'admission') {
      return const AdmissionDashboard();
    } else {
      return const Scaffold(
        body: Center(child: Text('Unknown role')),
      );
    }
  }
}
