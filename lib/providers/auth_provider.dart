import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  User? user;
  String? role;

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    user = firebaseUser;
    if (user != null) {
      final doc = await _db.collection('users').doc(user!.uid).get();
      role = doc.data()?['role'];
    } else {
      role = null;
    }
    notifyListeners();
  }

  bool get isLoggedIn => user != null;
}
