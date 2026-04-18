import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/scan_history.dart';

class FirebaseService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Auth ──────────────────────────────────────────────

  Future<UserCredential> register(String email, String password, String name) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email, password: password,
    );
    await cred.user!.updateDisplayName(name);
    await _firestore.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
      'totalScans': 0,
    });
    return cred;
  }

  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email, password: password,
    );
  }

  Future<void> logout() async => await _auth.signOut();

  Future<void> updateProfile(String name) async {
    await _auth.currentUser!.updateDisplayName(name);
    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .update({'name': name});
  }

  // ── History ───────────────────────────────────────────

  Future<void> saveScan(ScanHistory scan) async {
    final uid = currentUser!.uid;

    // Upload image to Firebase Storage
    String? imageUrl;
    if (scan.imagePath != null) {
      final ref = _storage
          .ref()
          .child('scans/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(File(scan.imagePath!));
      imageUrl = await ref.getDownloadURL();
    }

    // Save to Firestore
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('scans')
        .add(scan.toMap(imageUrl: imageUrl));

    // Increment scan counter
    await _firestore
        .collection('users')
        .doc(uid)
        .update({'totalScans': FieldValue.increment(1)});
  }

  Future<List<ScanHistory>> getHistory() async {
    final uid = currentUser!.uid;
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('scans')
        .orderBy('scannedAt', descending: true)
        .limit(50)
        .get();

    return snapshot.docs
        .map((doc) => ScanHistory.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> deleteScan(String scanId) async {
    final uid = currentUser!.uid;
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('scans')
        .doc(scanId)
        .delete();
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final doc = await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .get();
    return doc.data();
  }
}