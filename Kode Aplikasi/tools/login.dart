import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Secure sign-in with email and password
  Future<User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // You can handle specific error codes here, e.g., 'user-not-found', 'wrong-password'
      print(e.message);
      return null;
    }
  }

  // Secure sign-up with email and password
  Future<User?> signUpWithEmailAndPassword(
    String username,
    String email,
    String password,
  ) async {
    try {
      // 1. Create user with Firebase Auth
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;

      if (user != null) {
        // 2. Save additional user info to Firestore using the UID as document ID
        await _firestore.collection('users').doc(user.uid).set({
          'username': username,
          'email': email,
          // DO NOT SAVE THE PASSWORD HERE
        });
      }
      return user;
    } on FirebaseAuthException catch (e) {
      print(e.message);
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
