import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/car_service.dart';
import '../sell/sell_car_page.dart';
import 'edit_car_page.dart';

class MyCarsPage extends StatefulWidget {
  const MyCarsPage({super.key});

  @override
  State<MyCarsPage> createState() =>
      _MyCarsPageState();
}

class _MyCarsPageState extends State<MyCarsPage> {
  final CarService _carService =
      CarService();

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refresh() async {
    setState(() {});
  }

  // ============================================================
  // TAMBAH MOBIL
  // ============================================================

  Future<void> _addCar() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const SellCarPage(),
      ),
    );

    // Stream Firestore akan otomatis
    // memperbarui daftar setelah kembali.
    if (mounted) {
      setState(() {});
    }
  }

  // ============================================================
  // EDIT MOBIL
  // ============================================================

  Future<void> _editCar(
    Map<String, dynamic> car,
  ) async {
    final bool? result =
        await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditCarPage(
          car: car,
        ),
      ),
    );

    if (result == true &&
        mounted) {
      setState(() {});
    }
  }

  // ============================================================
  // HAPUS MOBIL
  // ============================================================

  Future<void> _deleteCar(
    String carId,
    String carName,
  ) async {
    final bool? confirm =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Hapus Mobil?',
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus "$carName"?\n\nData mobil akan dihapus dari AutoHub.',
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
            'Mobil berhasil dihapus.',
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
            'Gagal menghapus mobil:\n$e',
          ),
          backgroundColor:
              Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // VALUE
  // ============================================================

  String _value(
    Map<String, dynamic> car,
    String key, {
    String fallback = '-',
  }) {
    final value = car[key];

    if (value == null ||
        value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  // ============================================================
  // IMAGE
  // ============================================================

  Widget _buildCarImage(
    String imageUrl,
  ) {
    if (imageUrl.isEmpty) {
      return Container(
        width: 125,
        height: 110,
        color: Colors.grey.shade200,
        child: const Icon(
          Icons.directions_car,
          size: 45,
          color: Colors.grey,
        ),
      );
    }

    return Image.network(
      imageUrl,
      width: 125,
      height: 110,
      fit: BoxFit.cover,
      errorBuilder: (
        context,
        error,
        stackTrace,
      ) {
        return Container(
          width: 125,
          height: 110,
          color: Colors.grey.shade200,
          child: const Icon(
            Icons.directions_car,
            size: 45,
            color: Colors.grey,
          ),
        );
      },
    );
  }

  // ============================================================
  // CAR CARD
  // ============================================================

  Widget _buildCarCard(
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
        _value(car, 'transmisi');

    final String bahanBakar =
        _value(car, 'bahanBakar');

    final String lokasi =
        _value(car, 'lokasi');

    final String imageUrl =
        _value(
      car,
      'imageUrl',
      fallback: '',
    );

    final String carName =
        '$merk $model';

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 16,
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
            color: Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 10,
            offset:
                const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ======================================================
          // INFORMASI MOBIL
          // ======================================================

          Padding(
            padding:
                const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                  child:
                      _buildCarImage(
                    imageUrl,
                  ),
                ),

                const SizedBox(
                  width: 14,
                ),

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
                          fontSize: 17,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 5,
                      ),

                      Text(
                        'Rp $harga',
                        style:
                            const TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Colors.blue,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _smallInfo(
                            Icons.category_outlined,
                            kategori,
                          ),
                          _smallInfo(
                            Icons
                                .calendar_today_outlined,
                            tahun,
                          ),
                          _smallInfo(
                            Icons.speed,
                            '$kilometer km',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ======================================================
          // DETAIL TAMBAHAN
          // ======================================================

          Padding(
            padding:
                const EdgeInsets.fromLTRB(
              12,
              0,
              12,
              12,
            ),
            child: Column(
              children: [
                _detailRow(
                  Icons.settings_outlined,
                  'Transmisi',
                  transmisi,
                ),
                _detailRow(
                  Icons.local_gas_station_outlined,
                  'Bahan Bakar',
                  bahanBakar,
                ),
                _detailRow(
                  Icons.location_on_outlined,
                  'Lokasi',
                  lokasi,
                ),
              ],
            ),
          ),

          const Divider(
            height: 1,
          ),

          // ======================================================
          // ACTION
          // ======================================================

          Padding(
            padding:
                const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child:
                      OutlinedButton.icon(
                    onPressed:
                        carId.isEmpty
                            ? null
                            : () {
                                _editCar(
                                  car,
                                );
                              },
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                    ),
                    label: const Text(
                      'Edit',
                    ),
                    style:
                        OutlinedButton.styleFrom(
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child:
                      ElevatedButton.icon(
                    onPressed:
                        carId.isEmpty
                            ? null
                            : () {
                                _deleteCar(
                                  carId,
                                  carName,
                                );
                              },
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 18,
                    ),
                    label: const Text(
                      'Hapus',
                    ),
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.red,
                      foregroundColor:
                          Colors.white,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),
                      ),
                    ),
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
  // SMALL INFO
  // ============================================================

  Widget _smallInfo(
    IconData icon,
    String text,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration:
          BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius:
            BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color:
                Colors.grey.shade600,
          ),
          const SizedBox(
            width: 4,
          ),
          Text(
            text,
            style:
                TextStyle(
              fontSize: 10,
              color:
                  Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DETAIL ROW
  // ============================================================

  Widget _detailRow(
    IconData icon,
    String title,
    String value,
  ) {
    if (value == '-') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 6,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color:
                Colors.grey.shade500,
          ),
          const SizedBox(
            width: 8,
          ),
          Text(
            '$title: ',
            style:
                TextStyle(
              fontSize: 12,
              color:
                  Colors.grey.shade600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style:
                  const TextStyle(
                fontSize: 12,
                fontWeight:
                    FontWeight.w600,
              ),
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
        children: [
          const SizedBox(
            height: 130,
          ),

          Icon(
            Icons
                .directions_car_outlined,
            size: 85,
            color:
                Colors.grey.shade300,
          ),

          const SizedBox(
            height: 16,
          ),

          const Center(
            child: Text(
              'Belum Ada Mobil',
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
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 30,
              ),
              child: Text(
                'Kamu belum memiliki mobil yang dijual di AutoHub.',
                textAlign:
                    TextAlign.center,
                style:
                    TextStyle(
                  color:
                      Colors.grey.shade600,
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 60,
            ),
            child:
                ElevatedButton.icon(
              onPressed: _addCar,
              icon: const Icon(
                Icons.add,
              ),
              label: const Text(
                'Tambah Mobil',
              ),
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.blue,
                foregroundColor:
                    Colors.white,
                padding:
                    const EdgeInsets
                        .symmetric(
                  vertical: 13,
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
        ],
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.grey.shade50,

      appBar: AppBar(
        title: const Text(
          'Mobil Saya',
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Refresh',
            icon: const Icon(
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
                      'Gagal mengambil data mobil.',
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
                      style:
                          TextStyle(
                        color:
                            Colors.grey.shade700,
                      ),
                    ),

                    const SizedBox(
                      height: 15,
                    ),

                    ElevatedButton.icon(
                      onPressed:
                          _refresh,
                      icon: const Icon(
                        Icons.refresh,
                      ),
                      label: const Text(
                        'Coba Lagi',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final docs =
              snapshot.data?.docs ?? [];

          // ======================================================
          // EMPTY
          // ======================================================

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
          // LIST
          // ======================================================

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.all(20),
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
                              .directions_car,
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
                              'Kendaraan Saya',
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
                              '${sortedDocs.length} mobil yang kamu jual',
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
                  height: 20,
                ),

                // ==================================================
                // DAFTAR
                // ==================================================

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                  children: [
                    const Text(
                      'Daftar Mobil',
                      style:
                          TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    Text(
                      '${sortedDocs.length} mobil',
                      style:
                          TextStyle(
                        fontSize: 12,
                        color:
                            Colors.grey.shade600,
                      ),
                    ),
                  ],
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

                    return _buildCarCard(
                      car,
                    );
                  },
                ),

                const SizedBox(
                  height: 10,
                ),
              ],
            ),
          );
        },
      ),

      // ==========================================================
      // TAMBAH MOBIL
      // ==========================================================

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _addCar,
        backgroundColor:
            Colors.blue,
        foregroundColor:
            Colors.white,
        icon: const Icon(
          Icons.add,
        ),
        label: const Text(
          'Tambah Mobil',
        ),
      ),
    );
  }
}