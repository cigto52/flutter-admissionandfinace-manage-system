import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Register a new user with role (finance/admission)
  Future<User?> register({
    required String email,
    required String password,
    required String role,
  }) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Save user role in Firestore
    await _firestore.collection('users').doc(userCredential.user!.uid).set({
      'email': email,
      'role': role,
    });

    return userCredential.user;
  }

  /// Login and return user info including role
  Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = userCredential.user;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final role = doc.data()?['role'];

    // ✅ Return both Firebase user and role
    return {
      'user': user,
      'role': role,
    };
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Get current Firebase user
  User? get currentUser => _auth.currentUser;
}
