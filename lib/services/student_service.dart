import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class StudentService {
  final _db = FirebaseFirestore.instance;

  /// Generate a unique student ID
  String generateStudentId() {
    final year = DateTime.now().year.toString();
    final random = DateTime.now().millisecondsSinceEpoch % 10000;
    return 'STU$year${random.toString().padLeft(4, '0')}';
  }

  /// Add a new student
  Future<void> addStudent(Student student) async {
    await _db.collection('students').doc(student.id).set(student.toMap());
  }

  /// Update an existing student (used by Admission only)
  Future<void> updateStudent(Student student) async {
    await _db.collection('students').doc(student.id).update(student.toMap());
  }

  /// 🔹 Update only payment status (used by Finance only)
  Future<void> updateStudentStatus(String id, String newStatus) async {
    final docRef = _db.collection('students').doc(id);
    final docSnap = await docRef.get();

    if (docSnap.exists) {
      await docRef.update({'status': newStatus});
    } else {
      throw Exception("Student with ID $id does not exist.");
    }
  }

  /// Delete a student by ID (used by Admission only)
  Future<void> deleteStudent(String id) async {
    await _db.collection('students').doc(id).delete();
  }

  /// Get a live stream of students (used by both)
  Stream<List<Student>> getStudents() {
    return _db
        .collection('students')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>?;

        if (data == null) {
          throw Exception('Invalid student data format');
        }

        return Student.fromMap(data, id: doc.id);
      }).toList();
    });
  }
}
