import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../services/profile_service.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic>? profile;

  const EditProfilePage({
    super.key,
    this.profile,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // ============================================================
  // CONTROLLER
  // ============================================================

  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _noHpController = TextEditingController();
  final _lokasiController = TextEditingController();

  // ============================================================
  // SERVICE
  // ============================================================

  final ProfileService _profileService = ProfileService();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final ImagePicker _imagePicker = ImagePicker();

  // ============================================================
  // VARIABLE FOTO
  // ============================================================

  File? _newProfileImage;

  String? _oldProfileImagePath;

  bool _isLoading = false;
  bool _isPickingImage = false;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _namaController.text =
        (widget.profile?['nama'] ?? '').toString();

    _noHpController.text =
        (widget.profile?['noHp'] ?? '').toString();

    _lokasiController.text =
        (widget.profile?['lokasi'] ?? '').toString();

    _oldProfileImagePath =
        widget.profile?['profileImagePath']?.toString();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _namaController.dispose();
    _noHpController.dispose();
    _lokasiController.dispose();

    super.dispose();
  }

  // ============================================================
  // PILIH FOTO
  // ============================================================

  Future<void> _pickProfileImage() async {
    if (_isPickingImage) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      // ========================================================
      // PILIH SATU FOTO DARI GALERI
      // ========================================================

      final XFile? pickedImage =
          await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (pickedImage == null) {
        return;
      }

      // ========================================================
      // CROP FOTO
      // ========================================================

      final CroppedFile? croppedImage =
          await ImageCropper().cropImage(
        sourcePath: pickedImage.path,
        compressQuality: 90,
        maxWidth: 800,
        maxHeight: 800,
        aspectRatio: const CropAspectRatio(
          ratioX: 1,
          ratioY: 1,
        ),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Atur Foto Profil',
            toolbarColor: Colors.blue,
            toolbarWidgetColor: Colors.white,
            hideBottomControls: false,
            lockAspectRatio: true,
            initAspectRatio:
                CropAspectRatioPreset.square,
          ),
          IOSUiSettings(
            title: 'Atur Foto Profil',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPresets: [
              CropAspectRatioPreset.square,
            ],
          ),
        ],
      );

      if (croppedImage == null) {
        return;
      }

      // ========================================================
      // SIMPAN COPY FOTO KE FOLDER APLIKASI
      // AGAR TIDAK HILANG KARENA CACHE
      // ========================================================

      final Directory appDirectory =
          await getApplicationDocumentsDirectory();

      final String fileName =
          'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final String newPath =
          '${appDirectory.path}/$fileName';

      final File savedImage =
          await File(croppedImage.path).copy(newPath);

      if (!mounted) return;

      setState(() {
        _newProfileImage = savedImage;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Foto berhasil dipilih.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memilih foto: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  // ============================================================
  // HAPUS FOTO BARU
  // ============================================================

  void _removeNewImage() {
    setState(() {
      _newProfileImage = null;
    });
  }

  // ============================================================
  // HAPUS FOTO PROFIL LAMA
  // ============================================================

  void _removeOldImage() {
    setState(() {
      _oldProfileImagePath = null;
    });
  }

  // ============================================================
  // SIMPAN PROFILE
  // ============================================================

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = _auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kamu belum login.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String? profileImagePath =
          _oldProfileImagePath;

      // ========================================================
      // KALAU USER MEMILIH FOTO BARU
      // ========================================================

      if (_newProfileImage != null) {
        profileImagePath =
            _newProfileImage!.path;
      }

      // ========================================================
      // UPDATE DATA PROFILE
      // ========================================================

      await _profileService.updateUserProfile(
        nama: _namaController.text.trim(),
        noHp: _noHpController.text.trim(),
        lokasi: _lokasiController.text.trim(),
      );

      // ========================================================
      // UPDATE PATH FOTO KE FIRESTORE
      // TANPA FIREBASE STORAGE
      // ========================================================

      await _firestore
          .collection('users')
          .doc(user.uid)
          .update({
        'profileImagePath': profileImagePath,
        'updatedAt':
            FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profil berhasil diperbarui.',
          ),
        ),
      );

      // ========================================================
      // KEMBALI KE PROFILE PAGE
      // ========================================================

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memperbarui profil: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // WIDGET FOTO PROFIL
  // ============================================================

  Widget _buildProfileImage() {
    // FOTO BARU
    if (_newProfileImage != null) {
      return CircleAvatar(
        radius: 75,
        backgroundColor: Colors.blue.shade50,
        backgroundImage:
            FileImage(_newProfileImage!),
      );
    }

    // FOTO LAMA
    if (_oldProfileImagePath != null &&
        _oldProfileImagePath!.isNotEmpty) {
      final File oldImage =
          File(_oldProfileImagePath!);

      if (oldImage.existsSync()) {
        return CircleAvatar(
          radius: 75,
          backgroundColor: Colors.blue.shade50,
          backgroundImage:
              FileImage(oldImage),
        );
      }
    }

    // BELUM ADA FOTO
    return CircleAvatar(
      radius: 75,
      backgroundColor: Colors.blue.shade50,
      child: const Icon(
        Icons.person,
        size: 75,
        color: Colors.blue,
      ),
    );
  }

  // ============================================================
  // TOMBOL FOTO
  // ============================================================

  Widget _buildPhotoButton() {
    return GestureDetector(
      onTap: _isPickingImage
          ? null
          : _pickProfileImage,
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
        ),
        child: _isPickingImage
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 27,
              ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                // ==================================================
                // FOTO PROFIL
                // ==================================================

                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _buildProfileImage(),

                          Positioned(
                            right: -3,
                            bottom: 0,
                            child:
                                _buildPhotoButton(),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Ketuk foto untuk mengganti',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),

                      // =================================================
                      // TOMBOL HAPUS FOTO
                      // =================================================

                      if (_newProfileImage != null ||
                          (_oldProfileImagePath !=
                                  null &&
                              _oldProfileImagePath!
                                  .isNotEmpty))
                        TextButton.icon(
                          onPressed:
                              _newProfileImage != null
                                  ? _removeNewImage
                                  : _removeOldImage,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          label: const Text(
                            'Hapus Foto',
                            style: TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 35),

                // ==================================================
                // JUDUL
                // ==================================================

                const Text(
                  'Informasi Profil',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Lengkapi informasi agar pembeli dapat mengenal penjual.',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 30),

                // ==================================================
                // NAMA
                // ==================================================

                TextFormField(
                  controller: _namaController,
                  textInputAction:
                      TextInputAction.next,

                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    hintText:
                        'Masukkan nama lengkap',
                    prefixIcon: const Icon(
                      Icons.person,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Nama wajib diisi.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // ==================================================
                // NOMOR HP
                // ==================================================

                TextFormField(
                  controller: _noHpController,
                  keyboardType:
                      TextInputType.phone,
                  textInputAction:
                      TextInputAction.next,

                  decoration: InputDecoration(
                    labelText: 'Nomor HP',
                    hintText:
                        'Contoh: 081234567890',
                    prefixIcon: const Icon(
                      Icons.phone,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Nomor HP wajib diisi.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // ==================================================
                // LOKASI
                // ==================================================

                TextFormField(
                  controller: _lokasiController,
                  textInputAction:
                      TextInputAction.done,

                  decoration: InputDecoration(
                    labelText: 'Lokasi',
                    hintText:
                        'Contoh: Laguboti, Toba',
                    prefixIcon: const Icon(
                      Icons.location_on,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Lokasi wajib diisi.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 30),

                // ==================================================
                // BUTTON SIMPAN
                // ==================================================

                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : _saveProfile,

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
                            'Simpan Perubahan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}