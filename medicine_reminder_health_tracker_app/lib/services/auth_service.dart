import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<String> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user?.updateDisplayName(name);

      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email,
        'createdAt': DateTime.now().toIso8601String(),
      });

      notifyListeners();
      return name;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } catch (_) {
      if (_auth.currentUser != null) {
        notifyListeners();
        return name;
      }
      throw const AuthException(
        'Account eka create karanna bari una. Please try again.',
      );
    }
  }

  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
      return await getCurrentUserName();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } catch (_) {
      if (_auth.currentUser != null) {
        notifyListeners();
        return await getCurrentUserName();
      }
      throw const AuthException('Login wenna bari una. Please try again.');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  Future<String> getCurrentUserName() async {
    final user = _auth.currentUser;
    final displayName = user?.displayName?.trim();

    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }

    if (user == null) {
      return 'User';
    }

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final data = userDoc.data();
      final storedName = data?['name']?.toString().trim();

      if (storedName != null && storedName.isNotEmpty) {
        return storedName;
      }
    } catch (_) {
      // A missing profile should not block login or show a technical error.
    }

    return user.email?.split('@').first ?? 'User';
  }

  AuthException _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return const AuthException('No user found with this email.');
      case 'wrong-password':
        return const AuthException('Wrong password provided.');
      case 'email-already-in-use':
        return const AuthException('Email already in use.');
      case 'weak-password':
        return const AuthException('Password should be at least 6 characters.');
      default:
        return const AuthException('An error occurred. Please try again.');
    }
  }
}
