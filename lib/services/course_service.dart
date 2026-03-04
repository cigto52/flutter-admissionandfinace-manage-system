import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class CourseService {
  final _db = FirebaseFirestore.instance;

  // Add a course
  Future<void> addCourse(Course course) async {
    await _db.collection('courses').doc(course.id).set(course.toMap());
  }

  // Stream of all courses
  Stream<List<Course>> getCourses() {
    return _db.collection('courses')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Course.fromMap(d.id, d.data())).toList());
  }
}
