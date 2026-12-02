import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance =
      NotificationService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // ============================================================
  // COLLECTION USER
  // ============================================================

  CollectionReference<Map<String, dynamic>>
      _notificationCollection() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('notifications');
  }

  // ============================================================
  // TAMBAH NOTIFIKASI
  // ============================================================

  Future<void> addNotification({
    required String title,
    required String message,
    String type = 'general',
    String? carId,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      return;
    }

    await _notificationCollection().add({
      'title': title,
      'message': message,
      'type': type,
      'carId': carId ?? '',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ============================================================
  // STREAM SEMUA NOTIFIKASI
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
      notificationStream() {
    return _notificationCollection()
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots();
  }

  // ============================================================
  // STREAM JUMLAH BELUM DIBACA
  // ============================================================

  Stream<int> unreadCountStream() {
    return _notificationCollection()
        .where(
          'isRead',
          isEqualTo: false,
        )
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.length,
        );
  }

  // ============================================================
  // TANDAI SATU NOTIFIKASI SUDAH DIBACA
  // ============================================================

  Future<void> markAsRead(
    String notificationId,
  ) async {
    await _notificationCollection()
        .doc(notificationId)
        .update({
      'isRead': true,
    });
  }

  // ============================================================
  // TANDAI SEMUA SUDAH DIBACA
  // ============================================================

  Future<void> markAllAsRead() async {
    final snapshot = await _notificationCollection()
        .where(
          'isRead',
          isEqualTo: false,
        )
        .get();

    if (snapshot.docs.isEmpty) {
      return;
    }

    final batch = _firestore.batch();

    for (final document in snapshot.docs) {
      batch.update(
        document.reference,
        {
          'isRead': true,
        },
      );
    }

    await batch.commit();
  }

  // ============================================================
  // HAPUS SATU NOTIFIKASI
  // ============================================================

  Future<void> deleteNotification(
    String notificationId,
  ) async {
    await _notificationCollection()
        .doc(notificationId)
        .delete();
  }

  // ============================================================
  // HAPUS SEMUA NOTIFIKASI
  // ============================================================

  Future<void> deleteAllNotifications() async {
    final snapshot =
        await _notificationCollection().get();

    if (snapshot.docs.isEmpty) {
      return;
    }

    final batch = _firestore.batch();

    for (final document in snapshot.docs) {
      batch.delete(document.reference);
    }

    await batch.commit();
  }

  // ============================================================
  // NOTIFIKASI SELAMAT DATANG
  // ============================================================

  Future<void> addWelcomeNotification() async {
    await addNotification(
      title: 'Selamat datang di AutoHub! 🚗',
      message:
          'Temukan mobil impianmu dan nikmati pengalaman jual beli mobil dengan mudah.',
      type: 'welcome',
    );
  }

  // ============================================================
  // NOTIFIKASI MOBIL DIPUBLIKASIKAN
  // ============================================================

  Future<void> addCarPublishedNotification({
    required String carId,
    required String carName,
  }) async {
    await addNotification(
      title: 'Mobil berhasil dipublikasikan 🚗',
      message:
          '$carName berhasil ditambahkan ke AutoHub dan sudah dapat dilihat oleh pengguna lain.',
      type: 'car_published',
      carId: carId,
    );
  }

  // ============================================================
  // NOTIFIKASI FAVORIT
  // ============================================================

  Future<void> addFavoriteNotification({
    required String carId,
    required String carName,
  }) async {
    await addNotification(
      title: 'Mobil ditambahkan ke favorit ❤️',
      message:
          '$carName telah disimpan ke daftar mobil favorit kamu.',
      type: 'favorite',
      carId: carId,
    );
  }

  // ============================================================
  // NOTIFIKASI PENJUALAN
  // ============================================================

  Future<void> addSaleNotification({
    required String carId,
    required String carName,
    required String message,
  }) async {
    await addNotification(
      title: 'Update penjualan 🚘',
      message: '$carName: $message',
      type: 'sale',
      carId: carId,
    );
  }
}