import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ⭐ This import is needed so logout can redirect to WelcomeScreen
import '../welcome_screen.dart';

class FinanceDashboard extends StatefulWidget {
  const FinanceDashboard({super.key});

  @override
  State<FinanceDashboard> createState() => _FinanceDashboardState();
}

class _FinanceDashboardState extends State<FinanceDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _searchQuery = '';
  String _selectedStatus = 'All Status';
  bool _isProcessing = false;

  // ⭐ FUNCTION: Toggles student payment status (Paid ↔ Unpaid)
  // You can customize the text, colors, or messages inside this function.
  Future<void> _togglePaymentStatus(String docId, String currentStatus) async {
    setState(() => _isProcessing = true);
    final newStatus = currentStatus == 'Paid' ? 'Unpaid' : 'Paid';

    try {
      await _firestore.collection('students').doc(docId).update({
        'status': newStatus,
      });

      // ⭐ Snackbar message after update
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment status updated to $newStatus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }

    setState(() => _isProcessing = false);
  }

  // ⭐ LOGOUT BUTTON ACTION
  // You can change navigation target screen here.
  Future<void> _logout() async {
    try {
      await _auth.signOut();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  // ⭐ HEADER (Top Section)
  // Contains:
  // - App logo
  // - App title
  // - Profile image (you can change image path)
  // - Logout button
  Widget _buildHeader() {
    final user = _auth.currentUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ---------- LEFT SIDE: LOGO + TITLE ----------
          Row(
            children: [
              // ⭐ Logo Box
              // Change background color here
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blueAccent,      // ← Change logo background color
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.school,
                  color: Colors.white,          // ← Change logo icon color
                  size: 28,                     // ← Change icon size
                ),
              ),

              const SizedBox(width: 12),

              // ⭐ App Title Text (Editable)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "University Management",     // ← Change text
                    style: TextStyle(
                      fontSize: 20,             // ← Title size
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Finance Portal",            // ← Subtitle
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,        // ← Subtitle color
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ---------- RIGHT SIDE: PROFILE + LOGOUT ----------
          Row(
            children: [
              // ⭐ PROFILE IMAGE
              // Change image at: assets/profile.jpg
              const CircleAvatar(
                radius: 20,                     // ← Change profile picture size
                backgroundImage: AssetImage('assets/profile.jpg'),  // ← Change image file
                backgroundColor: Colors.white,
              ),
              const SizedBox(width: 12),

              // ⭐ USER INFO TEXT
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    user?.email ?? 'User',      // ← Display logged-in user email
                    style: const TextStyle(
                      fontSize: 16,             // ← Font size
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "Finance Worker",           // ← You can change job title
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,             // ← Font size
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 12),

              // ⭐ LOGOUT BUTTON
              // You can change:
              // - Color
              // - Text
              // - Icon
              // - Shape
              ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout), // ← Change logout icon
                label: const Text("Logout"),    // ← Change logout text
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,     // ← Button background color
                  foregroundColor: Colors.black,      // ← Text & icon color
                  elevation: 0,
                  side: const BorderSide(color: Colors.black12), // ← Button border
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ⭐ MAIN UI SECTION
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // ← Screen background color
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24), // ← Page padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              // ---------- PAGE TITLE ----------
              const Text(
                "Finance Dashboard",        // ← Change title
                style: TextStyle(
                  fontSize: 22,             // ← Title size
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Manage student payments and generate reports",
                style: TextStyle(
                  fontSize: 15,             // ← Subtitle size
                  color: Colors.black54,    // ← Subtitle color
                ),
              ),
              const SizedBox(height: 20),

              // ---------- SEARCH BAR + FILTER ----------
              Row(
                children: [
                  // ⭐ SEARCH BAR
                  Expanded(
                    child: TextField(
                      onChanged: (value) =>
                          setState(() => _searchQuery = value.toLowerCase()),

                      // SEARCH BAR DESIGN
                      decoration: InputDecoration(
                        hintText: 'Search by name, ID, or course...', // ← Change placeholder text
                        prefixIcon: const Icon(Icons.search),         // ← Change search icon
                        filled: true,
                        fillColor: Colors.white,                      // ← Background color
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),    // ← Round edges
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // ⭐ STATUS DROPDOWN
                  // Options: All Status, Paid, Unpaid
                  DropdownButton<String>(
                    value: _selectedStatus,
                    items: const [
                      DropdownMenuItem(value: 'All Status', child: Text('All Status')),
                      DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                      DropdownMenuItem(value: 'Unpaid', child: Text('Unpaid')),
                    ],
                    onChanged: (value) =>
                        setState(() => _selectedStatus = value!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ---------- STUDENT TABLE ----------
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _firestore
                      .collection('students')
                      .orderBy('name')
                      .snapshots(),

                  // LOADING STATE
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // NO DATA MESSAGE
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("No student data available"));
                    }

                    // FILTER SEARCH RESULTS
                    final filtered = snapshot.data!.docs.where((doc) {
                      final data = doc.data();
                      final name = (data['name'] ?? '').toLowerCase();
                      final id = (data['studentid'] ?? '').toLowerCase();
                      final course = (data['course'] ?? '').toLowerCase();
                      final status = (data['status'] ?? 'Unpaid').toLowerCase();

                      final matchesSearch =
                          name.contains(_searchQuery) ||
                          id.contains(_searchQuery) ||
                          course.contains(_searchQuery);

                      final matchesFilter =
                          _selectedStatus == 'All Status' ||
                              status == _selectedStatus.toLowerCase();

                      return matchesSearch && matchesFilter;
                    }).toList();

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,                 // ← Table background
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      // TABLE SCROLLING
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        scrollDirection: Axis.horizontal,

                        // ⭐ DATA TABLE
                        // Change column names, sizes, colors here
                        child: DataTable(
                          columnSpacing: 30,
                          headingRowHeight: 50,
                          columns: const [
                            DataColumn(label: Text('Student ID')),
                            DataColumn(label: Text('Name')),
                            DataColumn(label: Text('Course')),
                            DataColumn(label: Text('Tuition Fee')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Action')), // Payment action button column
                          ],

                          // ⭐ TABLE ROW
                          rows: filtered.map((doc) {
                            final data = doc.data();
                            final isPaid = data['status'] == 'Paid';

                            return DataRow(
                              cells: [
                                DataCell(Text(data['studentid'] ?? 'N/A')),
                                DataCell(Text(data['name'] ?? 'N/A')),
                                DataCell(Text(data['course'] ?? 'N/A')),
                                DataCell(Text("\$${data['fee'] ?? 0}")),

                                // ⭐ STATUS BADGE (Red or Green)
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),

                                    // CHANGE STATUS COLOR HERE
                                    decoration: BoxDecoration(
                                      color: isPaid
                                          ? Colors.green.shade400    // ← Paid color
                                          : Colors.red.shade100,     // ← Unpaid color
                                      borderRadius: BorderRadius.circular(8),
                                    ),

                                    child: Text(
                                      data['status'] ?? 'Unpaid',
                                      style: TextStyle(
                                        color: isPaid
                                            ? Colors.white            // ← Paid text color
                                            : Colors.black,           // ← Unpaid text color
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),

                                // ⭐ STATUS TOGGLE BUTTON
                                // Changes Paid → Unpaid
                                DataCell(
                                  ElevatedButton(
                                    onPressed: _isProcessing
                                        ? null
                                        : () => _togglePaymentStatus(
                                              doc.id, data['status']),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isPaid
                                          ? Colors.green.shade50       // ← Unmark Paid bg
                                          : Colors.black,              // ← Mark Paid bg
                                      foregroundColor: isPaid
                                          ? Colors.green               // ← Unmark text color
                                          : Colors.white,              // ← Mark text color
                                    ),

                                    child: Text(
                                      isPaid ? "Unmark Paid" : "Mark Paid",
                                      style: TextStyle(
                                        color: isPaid
                                            ? Colors.green.shade800     // ← Unmark text color
                                            : Colors.white,             // ← Text color for mark
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
