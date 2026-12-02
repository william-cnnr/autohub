import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/login_page.dart';
import '../cars/my_cars_page.dart';
import '../cars/sales_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _profile;

  bool _isLoading = true;

  // Pengaturan notifikasi
  bool _notificationsEnabled = true;
  bool _messageNotifications = true;
  bool _favoriteNotifications = true;
  bool _promotionNotifications = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ============================================================
  // LOAD PROFILE
  // ============================================================

  Future<void> _loadProfile() async {
    final User? user = _auth.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final DocumentSnapshot<Map<String, dynamic>> document =
          await _firestore.collection('users').doc(user.uid).get();

      if (!mounted) return;

      if (document.exists) {
        final data = document.data() ?? {};

        setState(() {
          _profile = data;

          _notificationsEnabled =
              data['notificationsEnabled'] != false;

          _messageNotifications =
              data['messageNotifications'] != false;

          _favoriteNotifications =
              data['favoriteNotifications'] != false;

          _promotionNotifications =
              data['promotionNotifications'] != false;

          _isLoading = false;
        });
      } else {
        setState(() {
          _profile = {
            'nama': 'Pengguna AutoHub',
            'email': user.email ?? '',
            'noHp': '',
            'lokasi': '',
            'profileImagePath': '',
          };

          _notificationsEnabled = true;
          _messageNotifications = true;
          _favoriteNotifications = true;
          _promotionNotifications = true;

          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengambil data profil: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // EDIT PROFILE
  // ============================================================

  Future<void> _editProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePage(
          profile: _profile,
        ),
      ),
    );

    if (result == true) {
      await _loadProfile();
    }
  }

  // ============================================================
  // MOBIL SAYA
  // ============================================================

  Future<void> _openMyCars() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyCarsPage(),
      ),
    );
  }

  // ============================================================
  // PENJUALAN SAYA
  // ============================================================

  Future<void> _openSales() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SalesPage(),
      ),
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _logout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Keluar dari AutoHub?',
          ),
          content: const Text(
            'Apakah kamu yakin ingin logout dari akun ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    await _auth.signOut();

    if (!context.mounted) {
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  // ============================================================
  // PROFILE IMAGE
  // ============================================================

  Widget _buildProfileImage() {
    final String imagePath =
        (_profile?['profileImagePath'] ?? '').toString();

    if (imagePath.isNotEmpty) {
      final File file = File(imagePath);

      if (file.existsSync()) {
        return CircleAvatar(
          radius: 55,
          backgroundColor: Colors.blue.shade50,
          backgroundImage: FileImage(file),
        );
      }
    }

    return CircleAvatar(
      radius: 55,
      backgroundColor: Colors.blue.shade50,
      child: const Icon(
        Icons.person,
        size: 62,
        color: Colors.blue,
      ),
    );
  }

  // ============================================================
  // SIMPAN PENGATURAN NOTIFIKASI
  // ============================================================

  Future<void> _saveNotificationSettings() async {
    final User? user = _auth.currentUser;

    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).set(
        {
          'notificationsEnabled': _notificationsEnabled,
          'messageNotifications': _messageNotifications,
          'favoriteNotifications': _favoriteNotifications,
          'promotionNotifications': _promotionNotifications,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan pengaturan: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // HALAMAN NOTIFIKASI
  // ============================================================

  Future<void> _openNotificationSettings() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  25,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Pengaturan Notifikasi',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Atur notifikasi yang ingin kamu terima dari AutoHub.',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 15),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Notifikasi',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Aktifkan atau nonaktifkan semua notifikasi',
                      ),
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setModalState(() {
                          _notificationsEnabled = value;

                          if (!value) {
                            // Sub-notifikasi tidak dihapus,
                            // hanya sementara tidak aktif.
                          }
                        });

                        setState(() {});
                        _saveNotificationSettings();
                      },
                    ),

                    const Divider(),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Pesan',
                      ),
                      subtitle: const Text(
                        'Notifikasi pesan dari pengguna lain',
                      ),
                      value: _messageNotifications,
                      onChanged: !_notificationsEnabled
                          ? null
                          : (value) {
                              setModalState(() {
                                _messageNotifications = value;
                              });

                              setState(() {});
                              _saveNotificationSettings();
                            },
                    ),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Mobil Favorit',
                      ),
                      subtitle: const Text(
                        'Informasi terkait mobil yang kamu favoritkan',
                      ),
                      value: _favoriteNotifications,
                      onChanged: !_notificationsEnabled
                          ? null
                          : (value) {
                              setModalState(() {
                                _favoriteNotifications = value;
                              });

                              setState(() {});
                              _saveNotificationSettings();
                            },
                    ),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Promo & Informasi',
                      ),
                      subtitle: const Text(
                        'Promo dan informasi terbaru dari AutoHub',
                      ),
                      value: _promotionNotifications,
                      onChanged: !_notificationsEnabled
                          ? null
                          : (value) {
                              setModalState(() {
                                _promotionNotifications = value;
                              });

                              setState(() {});
                              _saveNotificationSettings();
                            },
                    ),

                    const SizedBox(height: 5),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Selesai',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    await _saveNotificationSettings();
  }

  // ============================================================
  // UBAH PASSWORD
  // ============================================================

  Future<void> _changePassword() async {
    final User? user = _auth.currentUser;

    if (user == null) return;

    if (user.providerData.every(
      (provider) => provider.providerId != 'password',
    )) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Akun ini tidak menggunakan login dengan password.',
          ),
        ),
      );

      return;
    }

    final TextEditingController passwordController =
        TextEditingController();

    final TextEditingController confirmController =
        TextEditingController();

    bool obscurePassword = true;
    bool obscureConfirm = true;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Ubah Password',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password baru',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setDialogState(() {
                            obscurePassword =
                                !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_outlined
                              : Icons
                                  .visibility_off_outlined,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: confirmController,
                    obscureText: obscureConfirm,
                    decoration: InputDecoration(
                      labelText: 'Konfirmasi password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setDialogState(() {
                            obscureConfirm =
                                !obscureConfirm;
                          });
                        },
                        icon: Icon(
                          obscureConfirm
                              ? Icons.visibility_outlined
                              : Icons
                                  .visibility_off_outlined,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Password minimal 6 karakter.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      false,
                    );
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      true,
                    );
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true) {
      passwordController.dispose();
      confirmController.dispose();
      return;
    }

    final String password =
        passwordController.text.trim();

    final String confirmation =
        confirmController.text.trim();

    passwordController.dispose();
    confirmController.dispose();

    if (password.length < 6) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password minimal 6 karakter.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    if (password != confirmation) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Konfirmasi password tidak sama.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    try {
      await user.updatePassword(password);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password berhasil diubah.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'requires-recent-login') {
        _showReauthenticationDialog();
      } else if (e.code == 'weak-password') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Password terlalu lemah.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal mengubah password: ${e.message ?? e.code}',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Terjadi kesalahan: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // RE-AUTHENTICATION
  // ============================================================

  Future<void> _showReauthenticationDialog() async {
    final User? user = _auth.currentUser;

    if (user == null) return;

    final TextEditingController passwordController =
        TextEditingController();

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Verifikasi Akun',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Untuk mengubah password, silakan masukkan password saat ini terlebih dahulu.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password saat ini',
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Verifikasi'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      passwordController.dispose();
      return;
    }

    final String currentPassword =
        passwordController.text.trim();

    passwordController.dispose();

    if (currentPassword.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password saat ini harus diisi.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    try {
      final AuthCredential credential =
          EmailAuthProvider.credential(
        email: user.email ?? '',
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(
        credential,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Akun berhasil diverifikasi. Silakan ulangi proses ubah password.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message =
          'Gagal memverifikasi akun.';

      if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message =
            'Password saat ini salah.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // VERIFIKASI EMAIL
  // ============================================================

  Future<void> _verifyEmail() async {
    final User? user = _auth.currentUser;

    if (user == null) return;

    if (user.emailVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email kamu sudah terverifikasi.',
          ),
        ),
      );

      return;
    }

    try {
      await user.sendEmailVerification();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email verifikasi telah dikirim. Silakan cek inbox email kamu.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengirim email verifikasi: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // HALAMAN KEAMANAN
  // ============================================================

  Future<void> _openSecuritySettings() async {
    final User? user = _auth.currentUser;

    if (user == null) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              20,
              20,
              25,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.security_outlined,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Keamanan Akun',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                const Text(
                  'Kelola keamanan dan akses akun AutoHub kamu.',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 15),

                // EMAIL
                ListTile(
                  contentPadding:
                      EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.email_outlined,
                      color: Colors.blue,
                    ),
                  ),
                  title: const Text(
                    'Email Akun',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    user.email ?? '-',
                  ),
                ),

                const Divider(),

                // STATUS EMAIL
                ListTile(
                  contentPadding:
                      EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: user.emailVerified
                          ? Colors.green.shade50
                          : Colors.orange.shade50,
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: Icon(
                      user.emailVerified
                          ? Icons.verified_outlined
                          : Icons.warning_amber_outlined,
                      color: user.emailVerified
                          ? Colors.green
                          : Colors.orange,
                    ),
                  ),
                  title: const Text(
                    'Verifikasi Email',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    user.emailVerified
                        ? 'Email sudah terverifikasi'
                        : 'Email belum terverifikasi',
                  ),
                  trailing: user.emailVerified
                      ? const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        )
                      : TextButton(
                          onPressed: () {
                            _verifyEmail();
                          },
                          child: const Text(
                            'Verifikasi',
                          ),
                        ),
                ),

                const Divider(),

                // UBAH PASSWORD
                ListTile(
                  contentPadding:
                      EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.lock_outline,
                      color: Colors.blue,
                    ),
                  ),
                  title: const Text(
                    'Ubah Password',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Ganti password akun AutoHub',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _changePassword();
                  },
                ),

                const SizedBox(height: 15),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                  child: const Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Jangan berikan password akun kamu kepada orang lain.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final User? user = _auth.currentUser;

    // ==========================================================
    // BELUM LOGIN
    // ==========================================================

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Profil',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Center(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const LoginPage(),
                ),
              );
            },
            icon: const Icon(
              Icons.login,
            ),
            label: const Text(
              'Login',
            ),
          ),
        ),
      );
    }

    // ==========================================================
    // LOADING
    // ==========================================================

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Profil Saya',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // ==========================================================
    // DATA PROFILE
    // ==========================================================

    final String nama =
        (_profile?['nama'] ??
                'Pengguna AutoHub')
            .toString();

    final String email =
        (_profile?['email'] ??
                user.email ??
                '-')
            .toString();

    final String noHp =
        (_profile?['noHp'] ?? '')
            .toString();

    final String lokasi =
        (_profile?['lokasi'] ?? '')
            .toString();

    // ==========================================================
    // PROFILE PAGE
    // ==========================================================

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadProfile,
            tooltip: 'Refresh',
            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: SingleChildScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // ==================================================
              // PROFILE HEADER
              // ==================================================

              const SizedBox(
                height: 10,
              ),

              _buildProfileImage(),

              const SizedBox(
                height: 16,
              ),

              Text(
                nama,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 6,
              ),

              Text(
                email,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              // ==================================================
              // EDIT PROFILE
              // ==================================================

              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: _editProfile,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 19,
                  ),
                  label: const Text(
                    'Edit Profil',
                  ),
                  style:
                      OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 20,
                    ),
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              // ==================================================
              // INFORMASI PROFIL
              // ==================================================

              _ProfileSection(
                title: 'Informasi Profil',
                children: [
                  _ProfileInfoItem(
                    icon: Icons.person_outline,
                    title: 'Nama',
                    value: nama,
                  ),
                  _ProfileInfoItem(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    value: email,
                  ),
                  _ProfileInfoItem(
                    icon: Icons.phone_outlined,
                    title: 'Nomor HP',
                    value: noHp.isEmpty
                        ? 'Belum diisi'
                        : noHp,
                  ),
                  _ProfileInfoItem(
                    icon:
                        Icons.location_on_outlined,
                    title: 'Lokasi',
                    value: lokasi.isEmpty
                        ? 'Belum diisi'
                        : lokasi,
                  ),
                ],
              ),

              const SizedBox(
                height: 20,
              ),

              // ==================================================
              // AKUN SAYA
              // ==================================================

              _ProfileSection(
                title: 'Akun Saya',
                children: [
                  _ProfileMenuItem(
                    icon: Icons
                        .directions_car_outlined,
                    title: 'Mobil Saya',
                    subtitle:
                        'Lihat dan kelola mobil yang kamu jual',
                    onTap: _openMyCars,
                  ),

                  _ProfileMenuItem(
                    icon: Icons.favorite_border,
                    title: 'Mobil Favorit',
                    subtitle:
                        'Mobil yang kamu simpan',
                    onTap: () {
                      _showComingSoon(
                        context,
                        'Mobil Favorit',
                      );
                    },
                  ),

                  _ProfileMenuItem(
                    icon: Icons.sell_outlined,
                    title: 'Penjualan Saya',
                    subtitle:
                        'Kelola status kendaraan yang dijual',
                    onTap: _openSales,
                  ),
                ],
              ),

              const SizedBox(
                height: 20,
              ),

              // ==================================================
              // PENGATURAN
              // ==================================================

              _ProfileSection(
                title: 'Pengaturan',
                children: [
                  _ProfileMenuItem(
                    icon:
                        Icons.notifications_none,
                    title: 'Notifikasi',
                    subtitle:
                        _notificationsEnabled
                            ? 'Notifikasi sedang aktif'
                            : 'Notifikasi sedang dimatikan',
                    onTap:
                        _openNotificationSettings,
                  ),

                  _ProfileMenuItem(
                    icon:
                        Icons.security_outlined,
                    title: 'Keamanan',
                    subtitle:
                        'Password dan keamanan akun',
                    onTap:
                        _openSecuritySettings,
                  ),
                ],
              ),

              const SizedBox(
                height: 30,
              ),

              // ==================================================
              // LOGOUT
              // ==================================================

              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _logout(context);
                  },
                  icon: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  style:
                      OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Colors.red,
                    ),
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              // ==================================================
              // FOOTER
              // ==================================================

              Text(
                'AutoHub',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
              ),

              const SizedBox(
                height: 4,
              ),

              Text(
                'Jual beli mobil lebih mudah.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),

              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // COMING SOON
  // ============================================================

  void _showComingSoon(
    BuildContext context,
    String feature,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$feature akan kita buat selanjutnya.',
        ),
      ),
    );
  }
}

// ============================================================================
// PROFILE SECTION
// ============================================================================

class _ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ProfileSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(16),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// PROFILE INFO ITEM
// ============================================================================

class _ProfileInfoItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProfileInfoItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius:
              BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: Colors.blue,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.grey,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ============================================================================
// PROFILE MENU ITEM
// ============================================================================

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius:
              BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: Colors.blue,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
      ),
      onTap: onTap,
    );
  }
}