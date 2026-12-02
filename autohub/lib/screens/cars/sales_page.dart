import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/car_service.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() =>
      _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final CarService _carService =
      CarService();

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refresh() async {
    setState(() {});
  }

  // ============================================================
  // VALUE
  // ============================================================

  String _value(
    Map<String, dynamic> car,
    String key, {
    String fallback = '-',
  }) {
    final dynamic value = car[key];

    if (value == null ||
        value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  // ============================================================
  // UBAH STATUS
  // ============================================================

  Future<void> _changeStatus(
    String carId,
    bool currentStatus,
    String carName,
  ) async {
    final bool newStatus =
        !currentStatus;

    final String newStatusText =
        newStatus
            ? 'Masih Dijual'
            : 'Terjual';

    final bool? confirm =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Ubah Status Penjualan',
          ),
          content: Text(
            'Ubah status "$carName" menjadi "$newStatusText"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Batal',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Ubah Status',
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      await _carService.updateAvailability(
        carId,
        newStatus,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Status "$carName" berhasil diubah menjadi "$newStatusText".',
          ),
          backgroundColor:
              Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengubah status:\n$e',
          ),
          backgroundColor:
              Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // HAPUS PENJUALAN
  // ============================================================

  Future<void> _deleteSale(
    String carId,
    String carName,
  ) async {
    final bool? confirm =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Hapus Penjualan?',
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus listing "$carName"?\n\nData mobil akan dihapus dari AutoHub.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Batal',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.red,
                foregroundColor:
                    Colors.white,
              ),
              child: const Text(
                'Hapus',
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      await _carService.deleteCar(
        carId,
        '',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Penjualan berhasil dihapus.',
          ),
          backgroundColor:
              Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus penjualan:\n$e',
          ),
          backgroundColor:
              Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // IMAGE
  // ============================================================

  Widget _buildCarImage(
    String imageUrl,
  ) {
    if (imageUrl.isEmpty) {
      return Container(
        width: double.infinity,
        height: 190,
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(
            Icons.directions_car,
            size: 70,
            color: Colors.grey,
          ),
        ),
      );
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: 190,
      fit: BoxFit.cover,
      errorBuilder: (
        context,
        error,
        stackTrace,
      ) {
        return Container(
          width: double.infinity,
          height: 190,
          color: Colors.grey.shade200,
          child: const Center(
            child: Icon(
              Icons.directions_car,
              size: 70,
              color: Colors.grey,
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // STATUS CHIP
  // ============================================================

  Widget _buildStatusChip(
    bool isAvailable,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration:
          BoxDecoration(
        color: isAvailable
            ? Colors.green.shade50
            : Colors.red.shade50,
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            isAvailable
                ? Icons
                    .radio_button_checked
                : Icons
                    .check_circle,
            size: 14,
            color: isAvailable
                ? Colors.green.shade700
                : Colors.red.shade700,
          ),
          const SizedBox(
            width: 5,
          ),
          Text(
            isAvailable
                ? 'MASIH DIJUAL'
                : 'TERJUAL',
            style: TextStyle(
              fontSize: 10,
              fontWeight:
                  FontWeight.bold,
              color: isAvailable
                  ? Colors.green.shade700
                  : Colors.red.shade700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CAR CARD
  // ============================================================

  Widget _buildSaleCard(
    Map<String, dynamic> car,
  ) {
    final String carId =
        _value(
      car,
      'id',
      fallback: '',
    );

    final String merk =
        _value(car, 'merk');

    final String model =
        _value(car, 'model');

    final String tahun =
        _value(car, 'tahun');

    final String harga =
        _value(car, 'harga');

    final String kilometer =
        _value(car, 'kilometer');

    final String kategori =
        _value(
      car,
      'kategori',
      fallback: 'Kategori belum diatur',
    );

    final String transmisi =
        _value(
      car,
      'transmisi',
    );

    final String lokasi =
        _value(
      car,
      'lokasi',
    );

    final String imageUrl =
        _value(
      car,
      'imageUrl',
      fallback: '',
    );

    final bool isAvailable =
        car['isAvailable'] != false;

    final String carName =
        '$merk $model';

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(alpha: 0.04),
            blurRadius: 10,
            offset:
                const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // ======================================================
          // FOTO
          // ======================================================

          ClipRRect(
            borderRadius:
                const BorderRadius.only(
              topLeft:
                  Radius.circular(18),
              topRight:
                  Radius.circular(18),
            ),
            child:
                _buildCarImage(
              imageUrl,
            ),
          ),

          // ======================================================
          // INFORMASI
          // ======================================================

          Padding(
            padding:
                const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          Text(
                            carName,
                            maxLines: 2,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 6,
                          ),

                          Text(
                            'Rp $harga',
                            style:
                                const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                              color:
                                  Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    _buildStatusChip(
                      isAvailable,
                    ),
                  ],
                ),

                const SizedBox(
                  height: 14,
                ),

                // ==================================================
                // DETAIL
                // ==================================================

                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _infoChip(
                      Icons.category_outlined,
                      kategori,
                    ),
                    _infoChip(
                      Icons
                          .calendar_today_outlined,
                      tahun,
                    ),
                    _infoChip(
                      Icons.speed,
                      '$kilometer km',
                    ),
                    _infoChip(
                      Icons.settings_outlined,
                      transmisi,
                    ),
                    _infoChip(
                      Icons.location_on_outlined,
                      lokasi,
                    ),
                  ],
                ),

                const SizedBox(
                  height: 18,
                ),

                // ==================================================
                // STATUS
                // ==================================================

                Container(
                  width:
                      double.infinity,
                  padding:
                      const EdgeInsets.all(
                    13,
                  ),
                  decoration:
                      BoxDecoration(
                    color: isAvailable
                        ? Colors.green
                            .shade50
                        : Colors.red
                            .shade50,
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                    border: Border.all(
                      color: isAvailable
                          ? Colors.green
                              .shade100
                          : Colors.red
                              .shade100,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isAvailable
                            ? Icons
                                .visibility_outlined
                            : Icons
                                .check_circle_outline,
                        size: 20,
                        color:
                            isAvailable
                                ? Colors
                                    .green
                                    .shade700
                                : Colors
                                    .red
                                    .shade700,
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      Expanded(
                        child: Text(
                          isAvailable
                              ? 'Mobil ini masih ditampilkan sebagai kendaraan yang dijual.'
                              : 'Mobil ini ditandai sebagai kendaraan yang sudah terjual.',
                          style:
                              TextStyle(
                            fontSize: 12,
                            color: isAvailable
                                ? Colors.green
                                    .shade800
                                : Colors.red
                                    .shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 14,
                ),

                // ==================================================
                // ACTION
                // ==================================================

                Row(
                  children: [
                    Expanded(
                      child:
                          ElevatedButton.icon(
                        onPressed:
                            carId.isEmpty
                                ? null
                                : () {
                                    _changeStatus(
                                      carId,
                                      isAvailable,
                                      carName,
                                    );
                                  },
                        icon: Icon(
                          isAvailable
                              ? Icons
                                  .check_circle_outline
                              : Icons
                                  .restart_alt,
                          size: 18,
                        ),
                        label: Text(
                          isAvailable
                              ? 'Tandai Terjual'
                              : 'Tandai Dijual Lagi',
                        ),
                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              isAvailable
                                  ? Colors.red
                                  : Colors.green,
                          foregroundColor:
                              Colors.white,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              11,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    IconButton(
                      onPressed:
                          carId.isEmpty
                              ? null
                              : () {
                                  _deleteSale(
                                    carId,
                                    carName,
                                  );
                                },
                      tooltip:
                          'Hapus penjualan',
                      style:
                          IconButton.styleFrom(
                        backgroundColor:
                            Colors.red.shade50,
                        foregroundColor:
                            Colors.red,
                      ),
                      icon:
                          const Icon(
                        Icons
                            .delete_outline,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFO CHIP
  // ============================================================

  Widget _infoChip(
    IconData icon,
    String text,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration:
          BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius:
            BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color:
                Colors.grey.shade600,
          ),
          const SizedBox(
            width: 5,
          ),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color:
                  Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.all(20),
        children: [
          const SizedBox(
            height: 110,
          ),

          Icon(
            Icons
                .sell_outlined,
            size: 85,
            color:
                Colors.grey.shade300,
          ),

          const SizedBox(
            height: 18,
          ),

          const Center(
            child: Text(
              'Belum Ada Penjualan',
              style:
                  TextStyle(
                fontSize: 21,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Center(
            child: Text(
              'Kamu belum memiliki mobil yang dipublikasikan.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Colors.grey.shade600,
              ),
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
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          Colors.grey.shade50,

      appBar: AppBar(
        title: const Text(
          'Penjualan Saya',
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed:
                _refresh,
            tooltip:
                'Refresh',
            icon:
                const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      body: StreamBuilder<
          QuerySnapshot<
              Map<String, dynamic>>>(
        stream:
            _carService.getMyCars(),
        builder:
            (context, snapshot) {
          // ======================================================
          // LOADING
          // ======================================================

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          // ======================================================
          // ERROR
          // ======================================================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding:
                    const EdgeInsets.all(
                  20,
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 55,
                      color: Colors.red,
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    const Text(
                      'Gagal mengambil data penjualan.',
                      textAlign:
                          TextAlign.center,
                      style:
                          TextStyle(
                        fontSize: 17,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    Text(
                      '${snapshot.error}',
                      textAlign:
                          TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final docs =
              snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return _buildEmptyState();
          }

          // ======================================================
          // SORTING
          // ======================================================

          final sortedDocs =
              [...docs];

          sortedDocs.sort(
            (a, b) {
              final Timestamp?
                  dateA =
                  a.data()['createdAt']
                      as Timestamp?;

              final Timestamp?
                  dateB =
                  b.data()['createdAt']
                      as Timestamp?;

              if (dateA == null &&
                  dateB == null) {
                return 0;
              }

              if (dateA == null) {
                return 1;
              }

              if (dateB == null) {
                return -1;
              }

              return dateB.compareTo(
                dateA,
              );
            },
          );

          // ======================================================
          // HITUNG JUMLAH
          // ======================================================

          int onSale = 0;
          int sold = 0;

          for (final doc
              in sortedDocs) {
            final bool isAvailable =
                doc.data()['isAvailable'] !=
                    false;

            if (isAvailable) {
              onSale++;
            } else {
              sold++;
            }
          }

          // ======================================================
          // BODY
          // ======================================================

          return RefreshIndicator(
            onRefresh:
                _refresh,
            child:
                ListView(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.all(
                20,
              ),
              children: [
                // ==================================================
                // HEADER
                // ==================================================

                Container(
                  padding:
                      const EdgeInsets.all(
                    18,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        Colors.blue.shade50,
                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                    border: Border.all(
                      color:
                          Colors.blue.shade100,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration:
                            BoxDecoration(
                          color:
                              Colors.blue,
                          borderRadius:
                              BorderRadius.circular(
                            15,
                          ),
                        ),
                        child:
                            const Icon(
                          Icons
                              .sell_outlined,
                          color:
                              Colors.white,
                          size: 28,
                        ),
                      ),

                      const SizedBox(
                        width: 13,
                      ),

                      Expanded(
                        child:
                            Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            const Text(
                              'Penjualan Saya',
                              style:
                                  TextStyle(
                                fontSize:
                                    18,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),

                            const SizedBox(
                              height: 4,
                            ),

                            Text(
                              '${sortedDocs.length} kendaraan terdaftar',
                              style:
                                  TextStyle(
                                fontSize:
                                    12,
                                color: Colors
                                    .grey
                                    .shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 14,
                ),

                // ==================================================
                // STATISTIK
                // ==================================================

                Row(
                  children: [
                    Expanded(
                      child:
                          _buildStatCard(
                        title:
                            'Total',
                        value:
                            '${sortedDocs.length}',
                        icon: Icons
                            .directions_car,
                        color:
                            Colors.blue,
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child:
                          _buildStatCard(
                        title:
                            'Masih Dijual',
                        value:
                            '$onSale',
                        icon: Icons
                            .storefront_outlined,
                        color:
                            Colors.green,
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child:
                          _buildStatCard(
                        title:
                            'Terjual',
                        value:
                            '$sold',
                        icon: Icons
                            .check_circle_outline,
                        color:
                            Colors.red,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 24,
                ),

                const Text(
                  'Daftar Penjualan',
                  style:
                      TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                ...sortedDocs.map(
                  (doc) {
                    final Map<
                            String,
                            dynamic>
                        car = {
                      ...doc.data(),
                      'id': doc.id,
                    };

                    return _buildSaleCard(
                      car,
                    );
                  },
                ),

                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // STAT CARD
  // ============================================================

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(12),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color:
              Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 23,
            color: color,
          ),

          const SizedBox(
            height: 5,
          ),

          Text(
            value,
            style:
                const TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          Text(
            title,
            textAlign:
                TextAlign.center,
            style:
                TextStyle(
              fontSize: 9,
              color:
                  Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}