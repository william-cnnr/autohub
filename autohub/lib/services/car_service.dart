import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class CarService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // ============================================================
  // CLOUDINARY
  // ============================================================

  static const String _cloudName = 'nuh912sx';
  static const String _uploadPreset = 'autohub_images';

  // ============================================================
  // UPLOAD GAMBAR KE CLOUDINARY
  // ============================================================

  Future<String> _uploadImageToCloudinary(
    File imageFile,
  ) async {
    if (!await imageFile.exists()) {
      throw Exception(
        'File gambar tidak ditemukan.',
      );
    }

    try {
      final Uri url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      );

      final http.MultipartRequest request =
          http.MultipartRequest(
        'POST',
        url,
      );

      request.fields['upload_preset'] =
          _uploadPreset;

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
        ),
      );

      final http.StreamedResponse response =
          await request.send();

      final String responseBody =
          await response.stream.bytesToString();

      // ==========================================================
      // CEK RESPONSE CLOUDINARY
      // ==========================================================

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        String message =
            'Upload gambar gagal.';

        try {
          final Map<String, dynamic> data =
              jsonDecode(responseBody);

          final dynamic error =
              data['error'];

          if (error is Map &&
              error['message'] != null) {
            message =
                error['message'].toString();
          }
        } catch (_) {
          // Abaikan jika response bukan JSON.
        }

        throw Exception(
          '$message\n'
          'Kode HTTP: ${response.statusCode}',
        );
      }

      // ==========================================================
      // AMBIL URL GAMBAR
      // ==========================================================

      final Map<String, dynamic> data =
          jsonDecode(responseBody);

      final String? secureUrl =
          data['secure_url']?.toString();

      if (secureUrl == null ||
          secureUrl.trim().isEmpty) {
        throw Exception(
          'Cloudinary tidak mengembalikan URL gambar.',
        );
      }

      return secureUrl;
    } catch (e) {
      throw Exception(
        'Upload gambar ke Cloudinary gagal: $e',
      );
    }
  }

  // ============================================================
  // TAMBAH MOBIL
  // ============================================================

  Future<void> addCar({
    required String merk,
    required String model,
    required String tahun,
    required String harga,
    required String kilometer,
    required String kategori,
    required String transmisi,
    required String bahanBakar,
    required String kondisi,
    required String lokasi,
    required String deskripsi,
    File? imageFile,
  }) async {
    // ==========================================================
    // CEK LOGIN
    // ==========================================================

    final User? user =
        _auth.currentUser;

    if (user == null) {
      throw Exception(
        'Kamu harus login terlebih dahulu.',
      );
    }

    String imageUrl = '';

    // ==========================================================
    // UPLOAD GAMBAR
    // ==========================================================

    if (imageFile != null) {
      imageUrl =
          await _uploadImageToCloudinary(
        imageFile,
      );
    }

    // ==========================================================
    // BUAT DOKUMEN BARU
    // ==========================================================

    final DocumentReference<
        Map<String, dynamic>> carRef =
        _firestore
            .collection('cars')
            .doc();

    // ==========================================================
    // AMBIL DATA PROFILE PENJUAL
    // ==========================================================

    String sellerName =
        'Penjual AutoHub';

    String sellerEmail =
        user.email ?? '';

    try {
      final DocumentSnapshot<
          Map<String, dynamic>> userDoc =
          await _firestore
              .collection('users')
              .doc(user.uid)
              .get();

      if (userDoc.exists) {
        final Map<String, dynamic>?
            userData =
            userDoc.data();

        if (userData != null) {
          final String nama =
              (userData['nama'] ?? '')
                  .toString()
                  .trim();

          final String email =
              (userData['email'] ?? '')
                  .toString()
                  .trim();

          if (nama.isNotEmpty) {
            sellerName = nama;
          }

          if (email.isNotEmpty) {
            sellerEmail = email;
          }
        }
      }
    } catch (_) {
      // Jika profile gagal diambil,
      // gunakan data dari Firebase Auth.
    }

    // ==========================================================
    // SIMPAN KE FIRESTORE
    // ==========================================================

    try {
      await carRef.set({
        'userId': user.uid,

        // Data penjual
        'sellerName': sellerName,
        'sellerEmail': sellerEmail,

        // Data mobil
        'merk': merk,
        'model': model,
        'tahun': tahun,
        'harga': harga,
        'kilometer': kilometer,
        'kategori': kategori,
        'transmisi': transmisi,
        'bahanBakar': bahanBakar,
        'kondisi': kondisi,
        'lokasi': lokasi,
        'deskripsi': deskripsi,

        // Foto
        'imageUrl': imageUrl,

        // Status ketersediaan lama tetap disimpan
        // untuk kompatibilitas dengan data sebelumnya.
        // Tidak digunakan sebagai fitur CRUD kita.
        'isAvailable': true,

        // Waktu
        'createdAt':
            FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw Exception(
        'Gagal menyimpan data mobil ke Firestore.\n'
        'Kode: ${e.code}\n'
        'Pesan: ${e.message ?? 'Tidak diketahui'}',
      );
    } catch (e) {
      throw Exception(
        'Gagal menyimpan data mobil: $e',
      );
    }
  }

  // ============================================================
  // AMBIL SEMUA MOBIL
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
      getCars({
    int limit = 10,
  }) {
    return _firestore
        .collection('cars')
        .orderBy(
          'createdAt',
          descending: true,
        )
        .limit(limit)
        .snapshots();
  }

  // ============================================================
  // AMBIL MOBIL MILIK USER YANG LOGIN
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
      getMyCars() {
    final User? user =
        _auth.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('cars')
        .where(
          'userId',
          isEqualTo: user.uid,
        )
        .snapshots();
  }

  // ============================================================
  // AMBIL SATU MOBIL
  // ============================================================

  Future<
      DocumentSnapshot<Map<String, dynamic>>>
      getCar(
    String carId,
  ) async {
    return await _firestore
        .collection('cars')
        .doc(carId)
        .get();
  }

  // ============================================================
  // HAPUS MOBIL
  // ============================================================

  Future<void> deleteCar(
    String carId,
    String imageUrl,
  ) async {
    // ==========================================================
    // CEK LOGIN
    // ==========================================================

    final User? user =
        _auth.currentUser;

    if (user == null) {
      throw Exception(
        'Kamu harus login terlebih dahulu.',
      );
    }

    // ==========================================================
    // CEK KEPEMILIKAN MOBIL
    // ==========================================================

    try {
      final DocumentSnapshot<
          Map<String, dynamic>> carDoc =
          await _firestore
              .collection('cars')
              .doc(carId)
              .get();

      if (!carDoc.exists) {
        throw Exception(
          'Mobil tidak ditemukan.',
        );
      }

      final Map<String, dynamic>?
          carData =
          carDoc.data();

      final String ownerId =
          (carData?['userId'] ?? '')
              .toString();

      if (ownerId != user.uid) {
        throw Exception(
          'Kamu tidak memiliki izin untuk menghapus mobil ini.',
        );
      }

      // ========================================================
      // HAPUS DATA FIRESTORE
      // ========================================================

      await _firestore
          .collection('cars')
          .doc(carId)
          .delete();

      // ========================================================
      // CATATAN
      //
      // File gambar Cloudinary tidak dihapus
      // dari Flutter karena penghapusan asset
      // membutuhkan API Secret/server-side.
      // ========================================================
    } on FirebaseException catch (e) {
      throw Exception(
        'Gagal menghapus mobil.\n'
        'Kode: ${e.code}\n'
        'Pesan: ${e.message ?? 'Tidak diketahui'}',
      );
    } catch (e) {
      throw Exception(
        'Gagal menghapus mobil: $e',
      );
    }
  }

  // ============================================================
  // UPDATE MOBIL
  // ============================================================

  Future<void> updateCar({
    required String carId,
    required String merk,
    required String model,
    required String tahun,
    required String harga,
    required String kilometer,
    required String kategori,
    required String transmisi,
    required String bahanBakar,
    required String kondisi,
    required String lokasi,
    required String deskripsi,
    File? newImageFile,
    String oldImageUrl = '',
  }) async {
    // ==========================================================
    // CEK LOGIN
    // ==========================================================

    final User? user =
        _auth.currentUser;

    if (user == null) {
      throw Exception(
        'Kamu harus login terlebih dahulu.',
      );
    }

    // ==========================================================
    // CEK KEPEMILIKAN
    // ==========================================================

    final DocumentSnapshot<
        Map<String, dynamic>> carDoc =
        await _firestore
            .collection('cars')
            .doc(carId)
            .get();

    if (!carDoc.exists) {
      throw Exception(
        'Mobil tidak ditemukan.',
      );
    }

    final Map<String, dynamic>?
        existingData =
        carDoc.data();

    final String ownerId =
        (existingData?['userId'] ?? '')
            .toString();

    if (ownerId != user.uid) {
      throw Exception(
        'Kamu tidak memiliki izin untuk mengedit mobil ini.',
      );
    }

    // ==========================================================
    // URL GAMBAR
    // ==========================================================

    String imageUrl = oldImageUrl;

    // ==========================================================
    // UPLOAD GAMBAR BARU
    // ==========================================================

    if (newImageFile != null) {
      if (!await newImageFile.exists()) {
        throw Exception(
          'File gambar baru tidak ditemukan.',
        );
      }

      imageUrl =
          await _uploadImageToCloudinary(
        newImageFile,
      );
    }

    // ==========================================================
    // UPDATE DATA FIRESTORE
    // ==========================================================

    try {
      await _firestore
          .collection('cars')
          .doc(carId)
          .update({
        'merk': merk,
        'model': model,
        'tahun': tahun,
        'harga': harga,
        'kilometer': kilometer,
        'kategori': kategori,
        'transmisi': transmisi,
        'bahanBakar': bahanBakar,
        'kondisi': kondisi,
        'lokasi': lokasi,
        'deskripsi': deskripsi,
        'imageUrl': imageUrl,
        'updatedAt':
            FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw Exception(
        'Gagal memperbarui mobil.\n'
        'Kode: ${e.code}\n'
        'Pesan: ${e.message ?? 'Tidak diketahui'}',
      );
    } catch (e) {
      throw Exception(
        'Gagal memperbarui mobil: $e',
      );
    }
  }

  // ============================================================
  // UPDATE KETERSEDIAAN
  //
  // Method ini dipertahankan untuk kompatibilitas
  // dengan kode lama, tetapi tidak digunakan
  // dalam halaman Mobil Saya versi CRUD kita.
  // ============================================================

  Future<void> updateAvailability(
    String carId,
    bool isAvailable,
  ) async {
    final User? user =
        _auth.currentUser;

    if (user == null) {
      throw Exception(
        'Kamu harus login terlebih dahulu.',
      );
    }

    try {
      final DocumentSnapshot<
          Map<String, dynamic>> carDoc =
          await _firestore
              .collection('cars')
              .doc(carId)
              .get();

      if (!carDoc.exists) {
        throw Exception(
          'Mobil tidak ditemukan.',
        );
      }

      final String ownerId =
          (carDoc.data()?['userId'] ?? '')
              .toString();

      if (ownerId != user.uid) {
        throw Exception(
          'Kamu tidak memiliki izin untuk mengubah mobil ini.',
        );
      }

      await _firestore
          .collection('cars')
          .doc(carId)
          .update({
        'isAvailable': isAvailable,
      });
    } on FirebaseException catch (e) {
      throw Exception(
        'Gagal mengubah ketersediaan mobil.\n'
        'Kode: ${e.code}\n'
        'Pesan: ${e.message ?? 'Tidak diketahui'}',
      );
    } catch (e) {
      throw Exception(
        'Gagal mengubah ketersediaan mobil: $e',
      );
    }
  }
}