import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image/image.dart' as img;

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  // ============================================================
  // KOMPRES FOTO
  // ============================================================

  Future<String> _convertImageToBase64(
    File file,
  ) async {
    final bytes = await file.readAsBytes();

    img.Image? image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception(
        'Foto tidak dapat diproses.',
      );
    }

    // Pastikan ukuran tidak terlalu besar
    image = img.copyResize(
      image,
      width: 512,
      height: 512,
    );

    // Kompres menjadi JPG
    final compressedBytes = img.encodeJpg(
      image,
      quality: 70,
    );

    return base64Encode(compressedBytes);
  }

  // ============================================================
  // REGISTER
  // ============================================================

  Future<UserCredential> register({
    required String nama,
    required String email,
    required String password,
    required String noHp,
    required String lokasi,
    File? imageFile,
  }) async {
    // ----------------------------------------------------------
    // 1. BUAT AKUN FIREBASE AUTHENTICATION
    // ----------------------------------------------------------

    final credential =
        await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception(
        'Gagal membuat akun.',
      );
    }

    // ----------------------------------------------------------
    // 2. SIAPKAN FOTO
    // ----------------------------------------------------------

    String? profileImage;

    if (imageFile != null) {
      profileImage =
          await _convertImageToBase64(
        imageFile,
      );
    }

    // ----------------------------------------------------------
    // 3. BUAT USER MODEL
    // ----------------------------------------------------------

    final userModel = UserModel(
      uid: user.uid,
      nama: nama,
      email: email,
      noHp: noHp,
      lokasi: lokasi,
      role: 'user',
      createdAt: DateTime.now(),
    );

    // ----------------------------------------------------------
    // 4. SIMPAN PROFILE KE FIRESTORE
    // ----------------------------------------------------------

    final Map<String, dynamic> userData =
        userModel.toMap();

    // Kalau ada foto, simpan ke Firestore
    if (profileImage != null) {
      userData['profileImage'] =
          profileImage;
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(userData);

    return credential;
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    await _auth.signOut();
  }

  // ============================================================
  // GET USER PROFILE
  // ============================================================

  Future<UserModel?> getUserProfile(
    String uid,
  ) async {
    final document = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    if (!document.exists ||
        document.data() == null) {
      return null;
    }

    return UserModel.fromMap(
      document.data()!,
    );
  }
}