import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment_model.dart';

class PaymentService {
  final _db = FirebaseFirestore.instance;

  Future<void> addPayment(Payment payment) async {
    await _db.collection('payments').doc(payment.id).set(payment.toMap());
  }

  Stream<List<Payment>> getPayments() {
    return _db.collection('payments')
      .orderBy('date', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Payment.fromMap(d.data())).toList());
  }

  Future<void> updatePaymentStatus(String id, String status) async {
    await _db.collection('payments').doc(id).update({'status': status});
  }
}
