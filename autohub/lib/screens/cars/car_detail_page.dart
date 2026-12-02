import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/chat_service.dart';
import '../chat/chat_page.dart';

class CarDetailPage extends StatefulWidget {
  final Map<String, dynamic> car;

  const CarDetailPage({
    super.key,
    required this.car,
  });

  @override
  State<CarDetailPage> createState() => _CarDetailPageState();
}

class _CarDetailPageState extends State<CarDetailPage> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final ChatService _chatService =
      ChatService();

  late Map<String, dynamic> _car;

  bool _loading = true;
  bool _openingChat = false;

  @override
  void initState() {
    super.initState();

    _car = Map<String, dynamic>.from(widget.car);

    _loadCar();
  }

  // ============================================================
  // LOAD DATA MOBIL DARI FIRESTORE
  // ============================================================

  Future<void> _loadCar() async {
    try {
      String carId =
          (_car['id'] ?? _car['carId'] ?? '')
              .toString()
              .trim();

      if (carId.isEmpty) {
        if (mounted) {
          setState(() {
            _loading = false;
          });
        }
        return;
      }

      final DocumentSnapshot<
          Map<String, dynamic>> snapshot =
          await _firestore
              .collection('cars')
              .doc(carId)
              .get();

      if (snapshot.exists &&
          snapshot.data() != null) {
        _car = {
          ...snapshot.data()!,
          'id': snapshot.id,
        };
      }
    } catch (e) {
      // Gunakan data yang sudah ada
    }

    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  // ============================================================
  // HUBUNGI PENJUAL
  // LANGSUNG BUKA CHAT
  // ============================================================

  Future<void> _openChat() async {
    if (_openingChat) {
      return;
    }

    final User? currentUser =
        _auth.currentUser;

    // ----------------------------------------------------------
    // CEK LOGIN
    // ----------------------------------------------------------

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan login terlebih dahulu.',
          ),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // AMBIL DATA PENJUAL
    // ----------------------------------------------------------

    final String sellerId =
        (_car['userId'] ??
                _car['sellerId'] ??
                '')
            .toString()
            .trim();

    final String sellerName =
        (_car['sellerName'] ??
                'Penjual AutoHub')
            .toString()
            .trim();

    // ----------------------------------------------------------
    // AMBIL ID MOBIL
    // ----------------------------------------------------------

    final String carId =
        (_car['id'] ??
                _car['carId'] ??
                '')
            .toString()
            .trim();

    // ----------------------------------------------------------
    // JUDUL MOBIL
    // ----------------------------------------------------------

    final String merk =
        (_car['merk'] ?? '')
            .toString()
            .trim();

    final String model =
        (_car['model'] ?? '')
            .toString()
            .trim();

    String carTitle =
        '$merk $model'.trim();

    if (carTitle.isEmpty) {
      carTitle = 'Mobil AutoHub';
    }

    // ----------------------------------------------------------
    // VALIDASI SELLER
    // ----------------------------------------------------------

    if (sellerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ID penjual tidak ditemukan.',
          ),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // VALIDASI MOBIL
    // ----------------------------------------------------------

    if (carId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ID mobil tidak ditemukan.',
          ),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // TIDAK BOLEH CHAT DIRI SENDIRI
    // ----------------------------------------------------------

    if (currentUser.uid == sellerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kamu tidak dapat menghubungi mobil sendiri.',
          ),
        ),
      );

      return;
    }

    try {
      setState(() {
        _openingChat = true;
      });

      // --------------------------------------------------------
      // BUAT / AMBIL CHAT
      // --------------------------------------------------------

      final String chatId =
          await _chatService.createOrGetChat(
        sellerId: sellerId,
        sellerName: sellerName,
        carId: carId,
        carTitle: carTitle,
      );

      if (!mounted) {
        return;
      }

      // --------------------------------------------------------
      // LANGSUNG MASUK CHAT PAGE
      // --------------------------------------------------------

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatPage(
            chatId: chatId,
            sellerName: sellerName,
            carTitle: carTitle,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal membuka chat:\n$e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _openingChat = false;
        });
      }
    }
  }

  // ============================================================
  // HELPER
  // ============================================================

  String _getValue(
    String key, {
    String fallback = '-',
  }) {
    final dynamic value = _car[key];

    if (value == null) {
      return fallback;
    }

    final String text =
        value.toString().trim();

    if (text.isEmpty) {
      return fallback;
    }

    return text;
  }

  // ============================================================
  // FORMAT ANGKA
  // ============================================================

  String _formatNumber(dynamic value) {
    if (value == null) {
      return '-';
    }

    final num? number =
        num.tryParse(value.toString());

    if (number == null) {
      return value.toString();
    }

    final String raw =
        number.toInt().toString();

    final StringBuffer result =
        StringBuffer();

    for (int i = 0; i < raw.length; i++) {
      final int remaining =
          raw.length - i;

      result.write(raw[i]);

      if (remaining > 1 &&
          remaining % 3 == 1) {
        result.write('.');
      }
    }

    return result.toString();
  }

  String _formatPrice(dynamic value) {
    if (value == null) {
      return 'Harga tidak tersedia';
    }

    final num? number =
        num.tryParse(value.toString());

    if (number == null) {
      return value.toString();
    }

    return 'Rp ${_formatNumber(number)}';
  }

  // ============================================================
  // GAMBAR MOBIL
  // ============================================================

  Widget _buildCarImage() {
    final String imageUrl =
        _getValue(
          'imageUrl',
          fallback: '',
        );

    if (imageUrl.isEmpty) {
      return Container(
        width: double.infinity,
        height: 280,
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(
            Icons.directions_car_outlined,
            size: 90,
            color: Colors.grey,
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 280,
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,

        loadingBuilder:
            (
              context,
              child,
              loadingProgress,
            ) {
          if (loadingProgress == null) {
            return child;
          }

          return Container(
            color: Colors.grey.shade100,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        },

        errorBuilder:
            (
              context,
              error,
              stackTrace,
            ) {
          return Container(
            color: Colors.grey.shade200,
            child: const Center(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Gambar tidak dapat ditampilkan',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // INFO MOBIL
  // ============================================================

  Widget _buildInfo(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context)
                .colorScheme
                .primary,
            size: 24,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SELLER
  // ============================================================

  Widget _buildSeller() {
    final String sellerName =
        _getValue(
      'sellerName',
      fallback: 'Penjual AutoHub',
    );

    final String sellerEmail =
        _getValue(
      'sellerEmail',
      fallback: 'Email tidak tersedia',
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor:
                Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.10),
            child: Icon(
              Icons.person,
              color: Theme.of(context)
                  .colorScheme
                  .primary,
              size: 30,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Penjual',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  sellerName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  sellerEmail,
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        Colors.grey.shade600,
                  ),
                  overflow:
                      TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Detail Mobil',
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final String merk =
        _getValue(
      'merk',
      fallback: 'Mobil',
    );

    final String model =
        _getValue(
      'model',
      fallback: '',
    );

    final String title =
        model.isEmpty
            ? merk
            : '$merk $model';

    final String tahun =
        _getValue(
      'tahun',
      fallback: 'Tidak tersedia',
    );

    final String kilometerValue =
        _getValue(
      'kilometer',
      fallback: '',
    );

    final String kilometer =
        kilometerValue.isEmpty
            ? 'Tidak tersedia'
            : '${_formatNumber(kilometerValue)} km';

    final String kategori =
        _getValue(
      'kategori',
      fallback: 'Tidak tersedia',
    );

    final String transmisi =
        _getValue(
      'transmisi',
      fallback: 'Tidak tersedia',
    );

    final String bahanBakar =
        _getValue(
      'bahanBakar',
      fallback: 'Tidak tersedia',
    );

    final String kondisi =
        _getValue(
      'kondisi',
      fallback: 'Tidak tersedia',
    );

    final String lokasi =
        _getValue(
      'lokasi',
      fallback: 'Tidak tersedia',
    );

    final String deskripsi =
        _getValue(
      'deskripsi',
      fallback:
          'Tidak ada deskripsi mobil.',
    );

    return Scaffold(
      backgroundColor:
          Colors.grey.shade50,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        title: const Text(
          'Detail Mobil',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor:
            Colors.white,
        foregroundColor:
            Colors.black,
        elevation: 0,
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.only(
          bottom: 30,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // ----------------------------------------------------
            // GAMBAR
            // ----------------------------------------------------

            _buildCarImage(),

            const SizedBox(height: 18),

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  // ------------------------------------------------
                  // NAMA MOBIL
                  // ------------------------------------------------

                  Text(
                    title,
                    style:
                        const TextStyle(
                      fontSize: 25,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ------------------------------------------------
                  // LOKASI
                  // ------------------------------------------------

                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Colors
                            .grey.shade600,
                      ),

                      const SizedBox(
                        width: 5,
                      ),

                      Expanded(
                        child: Text(
                          lokasi,
                          style: TextStyle(
                            color: Colors
                                .grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ------------------------------------------------
                  // HARGA
                  // ------------------------------------------------

                  Text(
                    _formatPrice(
                      _car['harga'],
                    ),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          Theme.of(context)
                              .colorScheme
                              .primary,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ------------------------------------------------
                  // INFORMASI
                  // ------------------------------------------------

                  const Text(
                    'Informasi Mobil',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.5,
                    children: [
                      _buildInfo(
                        Icons.calendar_today_outlined,
                        'Tahun',
                        tahun,
                      ),
                      _buildInfo(
                        Icons.speed_outlined,
                        'Kilometer',
                        kilometer,
                      ),
                      _buildInfo(
                        Icons.category_outlined,
                        'Kategori',
                        kategori,
                      ),
                      _buildInfo(
                        Icons.settings_outlined,
                        'Transmisi',
                        transmisi,
                      ),
                      _buildInfo(
                        Icons.local_gas_station_outlined,
                        'Bahan Bakar',
                        bahanBakar,
                      ),
                      _buildInfo(
                        Icons.car_repair_outlined,
                        'Kondisi',
                        kondisi,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // ------------------------------------------------
                  // DESKRIPSI
                  // ------------------------------------------------

                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),
                    decoration:
                        BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                      border: Border.all(
                        color: Colors
                            .grey.shade200,
                      ),
                    ),
                    child: Text(
                      deskripsi,
                      style:
                          const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ------------------------------------------------
                  // PENJUAL
                  // ------------------------------------------------

                  const Text(
                    'Informasi Penjual',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _buildSeller(),

                  const SizedBox(height: 25),

                  // ------------------------------------------------
                  // HUBUNGI PENJUAL
                  // ------------------------------------------------

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child:
                        ElevatedButton.icon(
                      onPressed:
                          _openingChat
                              ? null
                              : _openChat,

                      icon: _openingChat
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color:
                                    Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons
                                  .chat_outlined,
                            ),

                      label: Text(
                        _openingChat
                            ? 'Membuka Chat...'
                            : 'Hubungi Penjual',
                        style:
                            const TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      style:
                          ElevatedButton.styleFrom(
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            14,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ------------------------------------------------
                  // KETERANGAN
                  // ------------------------------------------------

                  Center(
                    child: Text(
                      'Chat langsung dengan penjual melalui AutoHub',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            Colors.grey.shade600,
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
  }
}