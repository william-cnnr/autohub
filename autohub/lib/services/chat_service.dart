import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  // Membuat ID chat yang unik berdasarkan buyer, seller, dan mobil
  String createChatId({
    required String buyerId,
    required String sellerId,
    required String carId,
  }) {
    return '${buyerId}_${sellerId}_$carId';
  }

  // Membuat chat jika belum ada
  // Kalau sudah ada, gunakan chat yang sama
  Future<String> createOrGetChat({
    required String sellerId,
    required String sellerName,
    required String carId,
    required String carTitle,
  }) async {
    final User? currentUser = auth.currentUser;

    if (currentUser == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    if (sellerId.isEmpty) {
      throw Exception('ID penjual tidak ditemukan.');
    }

    if (carId.isEmpty) {
      throw Exception('ID mobil tidak ditemukan.');
    }

    if (currentUser.uid == sellerId) {
      throw Exception(
        'Kamu tidak dapat menghubungi mobil milik sendiri.',
      );
    }

    final String chatId = createChatId(
      buyerId: currentUser.uid,
      sellerId: sellerId,
      carId: carId,
    );

    final DocumentReference<Map<String, dynamic>> chatRef =
        firestore.collection('chats').doc(chatId);

    final DocumentSnapshot<Map<String, dynamic>> chatSnapshot =
        await chatRef.get();

    // Jika chat belum ada, buat chat baru
    if (!chatSnapshot.exists) {
      await chatRef.set({
        'buyerId': currentUser.uid,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'carId': carId,
        'carTitle': carTitle,
        'lastMessage': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    return chatId;
  }

  // Mengambil semua pesan
  Stream<QuerySnapshot<Map<String, dynamic>>> messages(
    String chatId,
  ) {
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Mengirim pesan
  Future<void> sendMessage({
    required String chatId,
    required String text,
  }) async {
    final User? currentUser = auth.currentUser;

    if (currentUser == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    final String message = text.trim();

    if (message.isEmpty) {
      return;
    }

    final DocumentReference<Map<String, dynamic>> chatRef =
        firestore.collection('chats').doc(chatId);

    await chatRef.collection('messages').add({
      'senderId': currentUser.uid,
      'text': message,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await chatRef.update({
      'lastMessage': message,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Chat milik buyer
  Stream<QuerySnapshot<Map<String, dynamic>>> myChats() {
    final User? currentUser = auth.currentUser;

    if (currentUser == null) {
      return const Stream.empty();
    }

    return firestore
        .collection('chats')
        .where(
          'buyerId',
          isEqualTo: currentUser.uid,
        )
        .snapshots();
  }
}