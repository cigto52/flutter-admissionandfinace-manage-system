import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id;
  final String name;
  final String email;
  final String course;
  final double fee;
  final String status;
  final DateTime createdAt;

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.course,
    required this.fee,
    required this.status,
    required this.createdAt,
  });

  factory Student.fromMap(Map<String, dynamic> data, {required String id}) {
    return Student(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      course: data['course'] ?? '',
      fee: (data['fee'] ?? 0).toDouble(),
      status: data['status'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'course': course,
      'fee': fee,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
