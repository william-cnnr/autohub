import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _noHpController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _passwordController = TextEditingController();

  final _authService = AuthService();
  final ImagePicker _imagePicker = ImagePicker();

  File? _profileImage;

  bool _isLoading = false;
  bool _obscurePassword = true;

  // ============================================================
  // PILIH FOTO PROFIL
  // ============================================================

  Future<void> _pickProfileImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,

        // Mengecilkan ukuran foto supaya aman disimpan di Firestore
        imageQuality: 50,
        maxWidth: 500,
        maxHeight: 500,
      );

      if (pickedFile == null) {
        return;
      }

      final file = File(pickedFile.path);

      // Cek ukuran file
      final bytes = await file.readAsBytes();

      // Maksimal sekitar 700 KB
      if (bytes.length > 700 * 1024) {
        _showMessage(
          'Ukuran foto terlalu besar. Silakan pilih foto lain.',
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        _profileImage = file;
      });
    } catch (e) {
      _showMessage(
        'Gagal memilih foto.',
      );
    }
  }

  // ============================================================
  // REGISTER
  // ============================================================

  Future<void> _register() async {
    if (_namaController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _noHpController.text.trim().isEmpty ||
        _lokasiController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _showMessage('Semua data wajib diisi.');
      return;
    }

    if (_passwordController.text.length < 6) {
      _showMessage('Password minimal 6 karakter.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // ==========================================================
      // BUAT AKUN FIREBASE
      // ==========================================================

      await _authService.register(
        nama: _namaController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        noHp: _noHpController.text.trim(),
        lokasi: _lokasiController.text.trim(),
      );

      // ==========================================================
      // USER YANG BARU DIBUAT
      // ==========================================================

      final user = FirebaseAuth.instance.currentUser;

      if (user != null && _profileImage != null) {
        // ========================================================
        // BACA FOTO
        // ========================================================

        final bytes = await _profileImage!.readAsBytes();

        // Ubah gambar menjadi Base64
        final base64Image = base64Encode(bytes);

        // ========================================================
        // SIMPAN FOTO KE FIRESTORE
        // ========================================================

        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'profileImageBase64': base64Image,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      _showMessage('Akun berhasil dibuat.');

      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      if (!mounted) return;

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String message = 'Registrasi gagal.';

      if (e.code == 'email-already-in-use') {
        message = 'Email sudah digunakan.';
      } else if (e.code == 'invalid-email') {
        message = 'Format email tidak valid.';
      } else if (e.code == 'weak-password') {
        message = 'Password terlalu lemah.';
      } else if (e.code == 'network-request-failed') {
        message = 'Tidak ada koneksi internet.';
      }

      _showMessage(message);
    } catch (e) {
      _showMessage(
        'Terjadi kesalahan. Silakan coba lagi.',
      );

      debugPrint('REGISTER ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _noHpController.dispose();
    _lokasiController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar AutoHub',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),

              // ==================================================
              // FOTO PROFIL
              // ==================================================

              Center(
                child: GestureDetector(
                  onTap: _isLoading
                      ? null
                      : _pickProfileImage,

                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 65,

                        backgroundColor:
                            Colors.blue.shade50,

                        backgroundImage:
                            _profileImage != null
                                ? FileImage(
                                    _profileImage!,
                                  )
                                : null,

                        child: _profileImage == null
                            ? const Icon(
                                Icons.person,
                                size: 65,
                                color: Colors.blue,
                              )
                            : null,
                      ),

                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration:
                              const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Tambahkan foto profil',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 28),

              // ==================================================
              // TITLE
              // ==================================================

              const Text(
                'Buat Akun AutoHub',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Daftar untuk membeli dan menjual mobil.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 30),

              // ==================================================
              // NAMA
              // ==================================================

              TextField(
                controller: _namaController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(
                    Icons.person_outline,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ==================================================
              // EMAIL
              // ==================================================

              TextField(
                controller: _emailController,
                keyboardType:
                    TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(
                    Icons.email_outlined,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ==================================================
              // NOMOR HP
              // ==================================================

              TextField(
                controller: _noHpController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP',
                  prefixIcon: Icon(
                    Icons.phone_outlined,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ==================================================
              // LOKASI
              // ==================================================

              TextField(
                controller: _lokasiController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Lokasi',
                  hintText:
                      'Contoh: Laguboti, Sumatera Utara',
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ==================================================
              // PASSWORD
              // ==================================================

              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword =
                            !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ==================================================
              // REGISTER BUTTON
              // ==================================================

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed:
                      _isLoading ? null : _register,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Daftar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 15),

              // ==================================================
              // LOGIN
              // ==================================================

              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        Navigator.pop(context);
                      },
                child: const Text(
                  'Sudah punya akun? Login',
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}