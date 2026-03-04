import 'package:flutter/material.dart';
import '../../models/student_model.dart';
import '../../services/student_service.dart';
import 'add_student_screen.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final StudentService service = StudentService();
  String searchQuery = '';
  String filterStatus = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Admissions Dashboard',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Registered Students',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Manage and register students (Finance updates status only)',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // 🔍 Search and filter
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) =>
                        setState(() => searchQuery = value.toLowerCase()),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search by name, ID, course, or email...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: filterStatus,
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All Status')),
                    DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                    DropdownMenuItem(value: 'Unpaid', child: Text('Unpaid')),
                  ],
                  onChanged: (value) => setState(() => filterStatus = value!),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 🧾 Student List Table
            Expanded(
              child: StreamBuilder<List<Student>>(
                stream: service.getStudents(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                        child: Text('No students registered yet.'));
                  }

                  // 🔍 Filtering and search
                  List<Student> students = snapshot.data!;
                  students = students.where((s) {
                    final matchSearch =
                        s.name.toLowerCase().contains(searchQuery) ||
                            s.email.toLowerCase().contains(searchQuery) ||
                            s.id.toLowerCase().contains(searchQuery) ||
                            s.course.toLowerCase().contains(searchQuery);

                    final matchStatus = filterStatus == 'All' ||
                        s.status.toLowerCase() == filterStatus.toLowerCase();

                    return matchSearch && matchStatus;
                  }).toList();

                  if (students.isEmpty) {
                    return const Center(child: Text('No students found.'));
                  }

                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: MaterialStateProperty.all(
                              const Color(0xFFF3F4F6),
                            ),
                            columns: const [
                              DataColumn(label: Text('Student ID')),
                              DataColumn(label: Text('Name')),
                              DataColumn(label: Text('Course')),
                              DataColumn(label: Text('Email')),
                              DataColumn(label: Text('Tuition Fee')),
                              DataColumn(label: Text('Payment Status')),
                              DataColumn(label: Text('Actions')),
                            ],
                            rows: students.map((s) {
                              final isPaid =
                                  s.status.toLowerCase() == 'paid';
                              return DataRow(cells: [
                                DataCell(Text(s.id)),
                                DataCell(Text(s.name)),
                                DataCell(Text(s.course)),
                                DataCell(Text(s.email)),
                                DataCell(
                                    Text('\$${s.fee.toStringAsFixed(0)}')),
                                DataCell(Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isPaid
                                        ? Colors.black
                                        : Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    isPaid ? 'Paid' : 'Unpaid',
                                    style: TextStyle(
                                      color: isPaid
                                          ? Colors.white
                                          : Colors.grey[800],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )),
                                // 🎯 Admission Actions (no status update)
                                DataCell(Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blueAccent),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AddStudentScreen(student: s),
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.redAccent),
                                      onPressed: () async {
                                        await service.deleteStudent(s.id);
                                        if (mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      'Student deleted')));
                                        }
                                      },
                                    ),
                                  ],
                                )),
                              ]);
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // ➕ Register New Student
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddStudentScreen()),
          );
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Register Student'),
      ),
    );
  }
}
