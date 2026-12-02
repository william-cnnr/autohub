import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // ============================================================
  // AMBIL DATA PROFILE
  // ============================================================

  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = _auth.currentUser;

    if (user == null) {
      return null;
    }

    final document = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    if (!document.exists) {
      return null;
    }

    return document.data();
  }

  // ============================================================
  // BUAT PROFILE USER
  // ============================================================

  Future<void> createUserProfile({
    required String nama,
    required String email,
    String noHp = '',
    String lokasi = '',
    Uint8List? imageBytes,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    String fotoBase64 = '';

    if (imageBytes != null) {
      fotoBase64 = base64Encode(imageBytes);
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set({
      'uid': user.uid,
      'nama': nama,
      'email': email,
      'noHp': noHp,
      'lokasi': lokasi,
      'fotoBase64': fotoBase64,
      'role': 'user',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ============================================================
  // UPDATE PROFILE + FOTO
  // ============================================================

  Future<void> updateUserProfileWithImage({
    required String nama,
    required String noHp,
    required String lokasi,
    Uint8List? imageBytes,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    final Map<String, dynamic> data = {
      'nama': nama,
      'noHp': noHp,
      'lokasi': lokasi,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Kalau user memilih foto baru
    if (imageBytes != null) {
      data['fotoBase64'] = base64Encode(imageBytes);
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update(data);
  }

  // ============================================================
  // UPDATE PROFILE TANPA FOTO
  // ============================================================

  Future<void> updateUserProfile({
    required String nama,
    required String noHp,
    required String lokasi,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'nama': nama,
      'noHp': noHp,
      'lokasi': lokasi,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}