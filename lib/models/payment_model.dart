import 'package:cloud_firestore/cloud_firestore.dart'; // Needed for Timestamp

class Payment {
  String id;
  String studentId;
  double amount;
  String status;
  DateTime date;

  Payment({
    required this.id,
    required this.studentId,
    required this.amount,
    required this.status,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'studentId': studentId,
        'amount': amount,
        'status': status,
        'date': Timestamp.fromDate(date), // Store as Timestamp in Firestore
      };

  factory Payment.fromMap(Map<String, dynamic> data) {
    final timestamp = data['date'];
    DateTime dateTime;

    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else if (timestamp is DateTime) {
      dateTime = timestamp;
    } else {
      dateTime = DateTime.now(); // fallback
    }

    return Payment(
      id: data['id'],
      studentId: data['studentId'],
      amount: (data['amount'] as num).toDouble(),
      status: data['status'],
      date: dateTime,
    );
  }
}
