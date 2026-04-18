import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';

enum AuthState { idle, loading, success, error }

class AppAuthProvider extends ChangeNotifier {
  final _service = FirebaseService();

  AuthState _state = AuthState.idle;
  String _errorMessage = '';
  User? get currentUser => _service.currentUser;
  Stream<User?> get authStateChanges => _service.authStateChanges;

  AuthState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoggedIn => currentUser != null;

  Future<bool> register(String name, String email, String password) async {
    _setState(AuthState.loading);
    try {
      await _service.register(email, password, name);
      _setState(AuthState.success);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_friendlyError(e.code));
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setState(AuthState.loading);
    try {
      await _service.login(email, password);
      _setState(AuthState.success);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_friendlyError(e.code));
      return false;
    }
  }

  Future<void> logout() async {
    await _service.logout();
    _setState(AuthState.idle);
  }

  Future<bool> updateProfile(String name) async {
    _setState(AuthState.loading);
    try {
      await _service.updateProfile(name);
      _setState(AuthState.success);
      return true;
    } catch (e) {
      _setError('Failed to update profile.');
      return false;
    }
  }

  String _friendlyError(String code) {
    return switch (code) {
      'email-already-in-use'  => 'This email is already registered.',
      'invalid-email'         => 'Please enter a valid email address.',
      'weak-password'         => 'Password must be at least 6 characters.',
      'user-not-found'        => 'No account found with this email.',
      'wrong-password'        => 'Incorrect password.',
      'too-many-requests'     => 'Too many attempts. Try again later.',
      _ => 'Authentication failed. Please try again.',
    };
  }

  void _setState(AuthState s) { _state = s; notifyListeners(); }
  void _setError(String msg)  { _errorMessage = msg; _setState(AuthState.error); }
}