import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/student_model.dart';
import '../../services/student_service.dart';

class AddStudentScreen extends StatefulWidget {
  final Student? student; // ← If not null, screen is in "Edit" mode

  const AddStudentScreen({super.key, this.student});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  // -----------------------------------------------------------
  // FORM CONTROLLERS — These hold user input
  // -----------------------------------------------------------
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _dob = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  // Default values
  String _gender = 'Male';
  String? _selectedCourse;
  String? _selectedCourseId;
  double _selectedFee = 0;

  final _studentService = StudentService();

  @override
  void initState() {
    super.initState();

    // ---------------------------------------------------------
    // PRE-FILL FIELDS IF EDITING A STUDENT
    // ---------------------------------------------------------
    if (widget.student != null) {
      _name.text = widget.student!.name;
      _email.text = widget.student!.email;
      _selectedCourse = widget.student!.course;
      _selectedFee = widget.student!.fee;
      // Other fields like dob/phone can also be loaded here if needed
    }
  }

  // -----------------------------------------------------------
  // SAVE STUDENT — Creates or Updates a Firestore Document
  // -----------------------------------------------------------
  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return; // Validate inputs

    final isEditing = widget.student != null;

    // Generate ID only for new students
    final id = isEditing ? widget.student!.id : _studentService.generateStudentId();

    try {
      final studentsRef = FirebaseFirestore.instance.collection('students');
      final profilesRef = FirebaseFirestore.instance.collection('student_profiles');

      // ⭐ 1) MAIN STUDENT DOCUMENT
      final studentData = {
        'studentid': id,
        'name': _name.text.trim(),
        'email': _email.text.trim(),
        'courseid': _selectedCourseId ?? '',
        'course': _selectedCourse!,
        'fee': _selectedFee,
        'status': isEditing ? widget.student!.status : 'Unpaid', // Default unpaid
        'createdAt': isEditing ? widget.student!.createdAt : DateTime.now(),
      };

      // This creates or updates the Firestore student document
      await studentsRef.doc(id).set(studentData, SetOptions(merge: true));

      // ⭐ 2) STUDENT PROFILE DOCUMENT (extra info)
      final profileData = {
        'studentid': id,
        'dob': _dob.text.trim(),
        'gender': _gender,
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
      };

      await profilesRef.doc(id).set(profileData, SetOptions(merge: true));

      // Success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Student updated successfully' : 'Student registered successfully'),
        ),
      );

      if (mounted) Navigator.pop(context); // Return to previous page
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving student: $e')),
      );
    }
  }

  // -----------------------------------------------------------
  // UI (Main Screen Layout)
  // -----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final isEditing = widget.student != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),

      // TOP BAR
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Student' : 'Register Student'),
        backgroundColor: Colors.white, // ← AppBar color
        foregroundColor: Colors.black, // ← Text + icons
        elevation: 1,
      ),

      body: Center(
        child: Container(
          width: 1000, // ← Form container width (desktop-friendly)
          margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          padding: const EdgeInsets.all(24),

          // Card-style container for the form
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------- FORM HEADER ----------------
                const Text(
                  'Student Registration Form',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Enter student information to register for admission',
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // FORM FIELDS — Organized in two columns (wrap layout)
                // ------------------------------------------------
                Wrap(
                  runSpacing: 20,
                  spacing: 24,
                  children: [
                    // FULL NAME FIELD
                    _buildTextField(
                      'Full Name *',
                      _name,
                      hint: 'John Doe',
                    ),

                    // GENDER DROPDOWN
                    _buildDropdownField(
                      label: 'Gender *',
                      value: _gender,
                      items: const ['Male', 'Female', 'Other'],
                      onChanged: (val) => setState(() => _gender = val!),
                    ),

                    // DATE OF BIRTH FIELD
                    _buildDateField('Date of Birth *', _dob),

                    // EMAIL FIELD
                    _buildTextField(
                      'Email *',
                      _email,
                      hint: 'student@example.com',
                      keyboardType: TextInputType.emailAddress,
                    ),

                    // PHONE NUMBER
                    _buildTextField(
                      'Phone Number *',
                      _phone,
                      hint: '+1234567890',
                      keyboardType: TextInputType.phone,
                    ),

                    // ADDRESS
                    _buildTextField(
                      'Address *',
                      _address,
                      hint: '123 Main St, City, State',
                    ),

                    // -----------------------------------------------------------------
                    // COURSE DROPDOWN — Dynamically loaded from Firestore
                    // -----------------------------------------------------------------
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('courses')
                          .snapshots(),
                      builder: (context, snap) {
                        if (!snap.hasData) {
                          return const SizedBox(
                            width: 400,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final docs = snap.data!.docs;

                        return SizedBox(
                          width: 400,
                          child: DropdownButtonFormField<String>(
                            value: _selectedCourse,
                            hint: const Text('-- Select a Course --'),

                            // Show each course and its fee in dropdown
                            items: docs.map((d) {
                              return DropdownMenuItem<String>(
                                value: d['title'],
                                child: Text('${d['title']} (\$${d['fee']})'),
                              );
                            }).toList(),

                            // On change: Set course + fee
                            onChanged: (val) {
                              if (val == null) return;
                              setState(() {
                                _selectedCourse = val;
                                final selectedDoc =
                                    docs.firstWhere((d) => d['title'] == val);
                                _selectedCourseId = selectedDoc.id;
                                _selectedFee =
                                    (selectedDoc['fee'] as num).toDouble();
                              });
                            },

                            validator: (v) =>
                                v == null ? 'Select a course' : null,

                            decoration: _fieldDecoration('Select Course *'),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                // ---------------- SAVE + CLEAR BUTTONS ----------------
                const SizedBox(height: 32),

                Row(
                  children: [
                    // ⭐ SUBMIT BUTTON
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveStudent,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black, // ← Button color
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8), // ← Rounded button
                          ),
                        ),
                        child: Text(
                          isEditing ? 'Update Student' : 'Register Student',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // ⭐ CLEAR BUTTON
                    TextButton(
                      onPressed: () {
                        _formKey.currentState!.reset(); // Reset all validators

                        // Clear all text fields
                        _name.clear();
                        _email.clear();
                        _dob.clear();
                        _phone.clear();
                        _address.clear();

                        // Reset dropdowns
                        setState(() {
                          _selectedCourse = null;
                          _selectedCourseId = null;
                        });
                      },
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -----------------------------------------------------------
  // REUSABLE TEXT FIELD BUILDER
  // -----------------------------------------------------------
  // You can edit:
  // - Width
  // - Hint color & label style
  // - Border radius
  Widget _buildTextField(String label, TextEditingController controller,
      {String? hint, TextInputType? keyboardType}) {
    return SizedBox(
      width: 400,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: _fieldDecoration(label, hint: hint),
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
    );
  }

  // -----------------------------------------------------------
  // REUSABLE DROPDOWN FIELD
  // -----------------------------------------------------------
  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return SizedBox(
      width: 400,
      child: DropdownButtonFormField<String>(
        value: value,
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        decoration: _fieldDecoration(label),
      ),
    );
  }

  // -----------------------------------------------------------
  // DATE PICKER FIELD (with calendar icon)
  // -----------------------------------------------------------
  Widget _buildDateField(String label, TextEditingController controller) {
    return SizedBox(
      width: 400,
      child: TextFormField(
        controller: controller,
        decoration: _fieldDecoration(label, hint: 'mm/dd/yyyy').copyWith(
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        readOnly: true,

        // Open date picker
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: DateTime(2000),
            firstDate: DateTime(1970),
            lastDate: DateTime.now(),
          );

          if (date != null) {
            controller.text = '${date.month}/${date.day}/${date.year}';
          }
        },

        validator: (v) => v!.isEmpty ? 'Select date' : null,
      ),
    );
  }

  // -----------------------------------------------------------
  // REUSABLE DECORATION FOR TEXT FIELDS + DROPDOWNS
  // -----------------------------------------------------------
  InputDecoration _fieldDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,                 // ← Label text
      hintText: hint,                   // ← Placeholder
      filled: true,
      fillColor: const Color(0xFFF9FAFB), // ← Field background color

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // ← Field corners
        borderSide: BorderSide.none,
      ),

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
    );
  }
}
