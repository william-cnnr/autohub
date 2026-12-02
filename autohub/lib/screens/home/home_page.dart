import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/login_page.dart';
import '../auto_ai/auto_ai_page.dart';
import '../chat/chat_page.dart';
import '../favorite/favorites_page.dart';
import '../profile/profile_page.dart';
import '../sell/sell_car_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedCategory = 'Semua';
  String _searchKeyword = '';

  // ============================================================
  // LOGIN
  // ============================================================

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
    );
  }

  // ============================================================
  // PROFILE
  // ============================================================

  void _handleProfile(
    BuildContext context,
    User? user,
  ) {
    if (user == null) {
      _openLogin(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfilePage(),
      ),
    );
  }

  // ============================================================
  // JUAL MOBIL
  // ============================================================

  void _handleSell(
    BuildContext context,
    User? user,
  ) {
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Silakan login terlebih dahulu untuk menjual mobil.',
          ),
          action: SnackBarAction(
            label: 'LOGIN',
            onPressed: () {
              _openLogin(context);
            },
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SellCarPage(),
      ),
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void _showSearchDialog(BuildContext context) {
    final TextEditingController controller =
        TextEditingController(
      text: _searchKeyword,
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.search),
              SizedBox(width: 8),
              Text('Cari Mobil'),
            ],
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Contoh: Toyota Avanza',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onSubmitted: (value) {
              _applySearch(
                context,
                dialogContext,
                value,
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),
            if (_searchKeyword.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    _searchKeyword = '';
                  });

                  Navigator.pop(dialogContext);
                },
                child: const Text('Reset'),
              ),
            ElevatedButton(
              onPressed: () {
                _applySearch(
                  context,
                  dialogContext,
                  controller.text,
                );
              },
              child: const Text('Cari'),
            ),
          ],
        );
      },
    );
  }

  void _applySearch(
    BuildContext context,
    BuildContext dialogContext,
    String keyword,
  ) {
    setState(() {
      _searchKeyword = keyword.trim();
    });

    Navigator.pop(dialogContext);
  }

  // ============================================================
  // FILTER
  // ============================================================

  void _showFilterDialog(BuildContext context) {
    String selectedCategory = _selectedCategory;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
            context,
            setDialogState,
          ) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.tune),
                  SizedBox(width: 8),
                  Text('Filter Mobil'),
                ],
              ),
              content: DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Semua',
                    child: Text('Semua'),
                  ),
                  DropdownMenuItem(
                    value: 'SUV',
                    child: Text('SUV'),
                  ),
                  DropdownMenuItem(
                    value: 'Sedan',
                    child: Text('Sedan'),
                  ),
                  DropdownMenuItem(
                    value: 'MPV',
                    child: Text('MPV'),
                  ),
                  DropdownMenuItem(
                    value: 'Hatchback',
                    child: Text('Hatchback'),
                  ),
                  DropdownMenuItem(
                    value: 'Pickup',
                    child: Text('Pickup'),
                  ),
                  DropdownMenuItem(
                    value: 'Coupe',
                    child: Text('Coupe'),
                  ),
                  DropdownMenuItem(
                    value: 'Convertible',
                    child: Text('Convertible'),
                  ),
                  DropdownMenuItem(
                    value: 'Electric',
                    child: Text('Electric'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setDialogState(() {
                    selectedCategory = value;
                  });
                },
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedCategory = selectedCategory;
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Terapkan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================================================
  // CATEGORY
  // ============================================================

  void _selectCategory(
    BuildContext context,
    String category,
  ) {
    setState(() {
      _selectedCategory = category;
    });
  }

  // ============================================================
  // NOTIFICATION
  // ============================================================

  void _openNotifications(BuildContext context) {
    final User? user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      _openLogin(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsPage(),
      ),
    );
  }

  // ============================================================
  // CHAT
  // ============================================================

  void _openChat(BuildContext context) {
    final User? user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      _openLogin(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ChatListPage(),
      ),
    );
  }

  // ============================================================
  // FAVORITE
  // ============================================================

  void _openFavorite(BuildContext context) {
    final User? user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      _openLogin(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FavoritesPage(),
      ),
    );
  }

  // ============================================================
  // AUTO AI
  // ============================================================

  void _openAutoAI(BuildContext context) {
    final User? user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      _openLogin(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AutoAIPage(),
      ),
    );
  }

  // ============================================================
  // CHECK CAR FILTER
  // ============================================================

  bool _matchesCar(
    Map<String, dynamic> data,
  ) {
    final String kategori =
        (data['kategori'] ?? '')
            .toString()
            .toLowerCase()
            .trim();

    final String merk =
        (data['merk'] ?? '')
            .toString()
            .toLowerCase()
            .trim();

    final String model =
        (data['model'] ?? '')
            .toString()
            .toLowerCase()
            .trim();

    final String lokasi =
        (data['lokasi'] ?? '')
            .toString()
            .toLowerCase()
            .trim();

    final String search =
        _searchKeyword.toLowerCase().trim();

    // FILTER KATEGORI
    if (_selectedCategory != 'Semua') {
      if (kategori !=
          _selectedCategory.toLowerCase()) {
        return false;
      }
    }

    // FILTER SEARCH
    if (search.isNotEmpty) {
      final bool matchSearch =
          merk.contains(search) ||
          model.contains(search) ||
          kategori.contains(search) ||
          lokasi.contains(search);

      if (!matchSearch) {
        return false;
      }
    }

    // Hanya tampilkan mobil yang masih tersedia
    if (data['isAvailable'] == false) {
      return false;
    }

    return true;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream:
          FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        final User? user =
            authSnapshot.data;

        return Scaffold(
          backgroundColor:
              Colors.grey.shade50,

          // ====================================================
          // APP BAR
          // ====================================================

          appBar: AppBar(
            title: const Text(
              'AutoHub',
              style: TextStyle(
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Notifikasi',
                onPressed: () {
                  _openNotifications(
                    context,
                  );
                },
                icon: const Icon(
                  Icons.notifications_none,
                ),
              ),
              IconButton(
                tooltip: 'Chat',
                onPressed: () {
                  _openChat(context);
                },
                icon: const Icon(
                  Icons.chat_bubble_outline,
                ),
              ),
            ],
          ),

          // ====================================================
          // BODY
          // ====================================================

          body: SingleChildScrollView(
            padding:
                const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                const Text(
                  'Temukan mobil impianmu 🚗',
                  style:
                      TextStyle(
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                    height: 8),

                Text(
                  'Cari mobil baru dan bekas dari berbagai penjual.',
                  style:
                      TextStyle(
                    fontSize: 14,
                    color: Colors
                        .grey.shade600,
                  ),
                ),

                const SizedBox(
                    height: 16),

                // ==================================================
                // LOGIN / USER
                // ==================================================

                if (user == null)
                  SizedBox(
                    width:
                        double.infinity,
                    height: 50,
                    child:
                        ElevatedButton
                            .icon(
                      onPressed: () {
                        _openLogin(
                          context,
                        );
                      },
                      icon:
                          const Icon(
                        Icons.login,
                      ),
                      label:
                          const Text(
                        'Masuk / Daftar',
                        style:
                            TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                  )
                else
                  _UserWelcomeCard(
                    user: user,
                    onProfile: () {
                      _handleProfile(
                        context,
                        user,
                      );
                    },
                  ),

                const SizedBox(
                    height: 20),

                // ==================================================
                // QUICK BUTTON
                // ==================================================

                Row(
                  children: [
                    Expanded(
                      child:
                          ElevatedButton
                              .icon(
                        onPressed: () {
                          _handleSell(
                            context,
                            user,
                          );
                        },
                        icon:
                            const Icon(
                          Icons
                              .add_circle_outline,
                        ),
                        label:
                            const Text(
                          'Jual Mobil',
                        ),
                        style:
                            ElevatedButton
                                .styleFrom(
                          minimumSize:
                              const Size(
                            0,
                            48,
                          ),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              12,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                        width: 10),

                    Expanded(
                      child:
                          OutlinedButton
                              .icon(
                        onPressed: () {
                          _openFavorite(
                            context,
                          );
                        },
                        icon:
                            const Icon(
                          Icons
                              .favorite_border,
                        ),
                        label:
                            const Text(
                          'Favorit',
                        ),
                        style:
                            OutlinedButton
                                .styleFrom(
                          minimumSize:
                              const Size(
                            0,
                            48,
                          ),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                    height: 20),

                // ==================================================
                // SEARCH
                // ==================================================

                TextField(
                  readOnly: true,
                  onTap: () {
                    _showSearchDialog(
                      context,
                    );
                  },
                  decoration:
                      InputDecoration(
                    hintText:
                        'Cari merek, model, atau tipe mobil...',
                    prefixIcon:
                        const Icon(
                      Icons.search,
                    ),
                    suffixIcon:
                        IconButton(
                      tooltip:
                          'Filter',
                      onPressed: () {
                        _showFilterDialog(
                          context,
                        );
                      },
                      icon:
                          const Icon(
                        Icons.tune,
                      ),
                    ),
                    border:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),
                ),

                // ==================================================
                // SEARCH / FILTER STATUS
                // ==================================================

                if (_searchKeyword.isNotEmpty ||
                    _selectedCategory !=
                        'Semua') ...[
                  const SizedBox(
                      height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (_searchKeyword
                          .isNotEmpty)
                        Chip(
                          avatar:
                              const Icon(
                            Icons.search,
                            size: 16,
                          ),
                          label: Text(
                            _searchKeyword,
                          ),
                          onDeleted: () {
                            setState(() {
                              _searchKeyword =
                                  '';
                            });
                          },
                        ),
                      if (_selectedCategory !=
                          'Semua')
                        Chip(
                          avatar:
                              const Icon(
                            Icons.category,
                            size: 16,
                          ),
                          label: Text(
                            _selectedCategory,
                          ),
                          onDeleted: () {
                            setState(() {
                              _selectedCategory =
                                  'Semua';
                            });
                          },
                        ),
                    ],
                  ),
                ],

                const SizedBox(
                    height: 24),

                // ==================================================
                // CATEGORY
                // ==================================================

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                  children: [
                    const Text(
                      'Kategori',
                      style:
                          TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),
                    if (_selectedCategory !=
                            'Semua' ||
                        _searchKeyword
                            .isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedCategory =
                                'Semua';
                            _searchKeyword =
                                '';
                          });
                        },
                        child:
                            const Text(
                          'Reset',
                        ),
                      ),
                  ],
                ),

                const SizedBox(
                    height: 12),

                SizedBox(
                  height: 105,
                  child: ListView(
                    scrollDirection:
                        Axis.horizontal,
                    children: [
                      _CategoryItem(
                        icon:
                            Icons.apps_outlined,
                        title:
                            'Semua',
                        selected:
                            _selectedCategory ==
                                'Semua',
                        onTap: () {
                          _selectCategory(
                            context,
                            'Semua',
                          );
                        },
                      ),
                      _CategoryItem(
                        icon: Icons
                            .directions_car,
                        title: 'SUV',
                        selected:
                            _selectedCategory ==
                                'SUV',
                        onTap: () {
                          _selectCategory(
                            context,
                            'SUV',
                          );
                        },
                      ),
                      _CategoryItem(
                        icon: Icons
                            .directions_car_filled,
                        title:
                            'Sedan',
                        selected:
                            _selectedCategory ==
                                'Sedan',
                        onTap: () {
                          _selectCategory(
                            context,
                            'Sedan',
                          );
                        },
                      ),
                      _CategoryItem(
                        icon: Icons
                            .airport_shuttle,
                        title:
                            'MPV',
                        selected:
                            _selectedCategory ==
                                'MPV',
                        onTap: () {
                          _selectCategory(
                            context,
                            'MPV',
                          );
                        },
                      ),
                      _CategoryItem(
                        icon:
                            Icons.electric_car,
                        title:
                            'Electric',
                        selected:
                            _selectedCategory ==
                                'Electric',
                        onTap: () {
                          _selectCategory(
                            context,
                            'Electric',
                          );
                        },
                      ),
                      _CategoryItem(
                        icon:
                            Icons.local_shipping,
                        title:
                            'Pickup',
                        selected:
                            _selectedCategory ==
                                'Pickup',
                        onTap: () {
                          _selectCategory(
                            context,
                            'Pickup',
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                    height: 24),

                // ==================================================
                // MOBIL TERBARU
                // ==================================================

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _selectedCategory ==
                                'Semua'
                            ? 'Mobil Terbaru'
                            : 'Mobil $_selectedCategory',
                        style:
                            const TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _handleSell(
                          context,
                          user,
                        );
                      },
                      child:
                          const Text(
                        'Tambah Mobil',
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                    height: 12),

                // ==================================================
                // FIRESTORE CARS
                // ==================================================

                StreamBuilder<
                    QuerySnapshot<
                        Map<String,
                            dynamic>>>(
                  stream:
                      FirebaseFirestore
                          .instance
                          .collection(
                              'cars')
                          .orderBy(
                            'createdAt',
                            descending:
                                true,
                          )
                          .limit(30)
                          .snapshots(),
                  builder:
                      (
                    context,
                    snapshot,
                  ) {
                    if (snapshot
                            .connectionState ==
                        ConnectionState
                            .waiting) {
                      return const Center(
                        child: Padding(
                          padding:
                              EdgeInsets
                                  .all(
                            30,
                          ),
                          child:
                              CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (snapshot
                        .hasError) {
                      return Container(
                        width:
                            double.infinity,
                        padding:
                            const EdgeInsets
                                .all(
                          20,
                        ),
                        decoration:
                            BoxDecoration(
                          color: Colors
                              .red
                              .shade50,
                          borderRadius:
                              BorderRadius
                                  .circular(
                            16,
                          ),
                        ),
                        child:
                            Column(
                          children: [
                            Icon(
                              Icons
                                  .error_outline,
                              color: Colors
                                  .red
                                  .shade400,
                              size: 40,
                            ),
                            const SizedBox(
                                height:
                                    10),
                            const Text(
                              'Gagal mengambil data mobil.',
                              style:
                                  TextStyle(
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                            const SizedBox(
                                height:
                                    5),
                            Text(
                              '${snapshot.error}',
                              textAlign:
                                  TextAlign
                                      .center,
                              style:
                                  TextStyle(
                                fontSize:
                                    11,
                                color: Colors
                                    .grey
                                    .shade700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final List<
                            QueryDocumentSnapshot<
                                Map<String,
                                    dynamic>>>
                        cars =
                        snapshot.data?.docs ??
                            [];

                    final List<
                            QueryDocumentSnapshot<
                                Map<String,
                                    dynamic>>>
                        filteredCars =
                        cars.where(
                      (doc) {
                        return _matchesCar(
                          doc.data(),
                        );
                      },
                    ).toList();

                    if (filteredCars
                        .isEmpty) {
                      return _EmptyVehicleCard(
                        hasFilter:
                            _selectedCategory !=
                                    'Semua' ||
                                _searchKeyword
                                    .isNotEmpty,
                        onReset: () {
                          setState(() {
                            _selectedCategory =
                                'Semua';
                            _searchKeyword =
                                '';
                          });
                        },
                        onAddCar: () {
                          _handleSell(
                            context,
                            user,
                          );
                        },
                      );
                    }

                    return Column(
                      children:
                          filteredCars.map(
                        (doc) {
                          return _CarCard(
                            carId: doc.id,
                            data:
                                doc.data(),
                          );
                        },
                      ).toList(),
                    );
                  },
                ),

                const SizedBox(
                    height: 24),

                // ==================================================
                // CAR SERVICE
                // ==================================================

                Container(
                  width:
                      double.infinity,
                  padding:
                      const EdgeInsets
                          .all(
                    18,
                  ),
                  decoration:
                      BoxDecoration(
                    color: Colors
                        .orange
                        .shade50,
                    borderRadius:
                        BorderRadius
                            .circular(
                      18,
                    ),
                    border:
                        Border.all(
                      color: Colors
                          .orange
                          .shade100,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration:
                            BoxDecoration(
                          color: Colors
                              .orange
                              .shade100,
                          borderRadius:
                              BorderRadius
                                  .circular(
                            14,
                          ),
                        ),
                        child:
                            const Icon(
                          Icons
                              .build_circle_outlined,
                          color:
                              Colors.orange,
                          size: 30,
                        ),
                      ),
                      const SizedBox(
                          width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            const Text(
                              'Car Service',
                              style:
                                  TextStyle(
                                fontSize:
                                    17,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                            const SizedBox(
                                height:
                                    4),
                            Text(
                              'Cari layanan servis mobil terdekat.',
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
                      ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Fitur Car Service akan kita buat selanjutnya.',
                              ),
                            ),
                          );
                        },
                        child:
                            const Text(
                          'Buka',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                    height: 24),

                // ==================================================
                // AUTO AI
                // ==================================================

                Container(
                  width:
                      double.infinity,
                  padding:
                      const EdgeInsets
                          .all(
                    20,
                  ),
                  decoration:
                      BoxDecoration(
                    borderRadius:
                        BorderRadius
                            .circular(
                      18,
                    ),
                    color: Colors
                        .blue
                        .shade50,
                    border:
                        Border.all(
                      color: Colors
                          .blue
                          .shade100,
                    ),
                  ),
                  child:
                      Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons
                                .auto_awesome,
                            color:
                                Colors.blue,
                          ),
                          SizedBox(
                              width:
                                  8),
                          Text(
                            'AutoAI',
                            style:
                                TextStyle(
                              fontSize:
                                  18,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 10),

                      Text(
                        'Tanya tentang mobil, rekomendasi kendaraan, perbandingan mobil, dan berbagai informasi otomotif.',
                        style:
                            TextStyle(
                          color: Colors
                              .grey
                              .shade700,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(
                          height: 14),

                      SizedBox(
                        width:
                            double.infinity,
                        child:
                            ElevatedButton
                                .icon(
                          onPressed:
                              () {
                            _openAutoAI(
                              context,
                            );
                          },
                          icon:
                              const Icon(
                            Icons
                                .auto_awesome,
                          ),
                          label:
                              const Text(
                            'Chat dengan AutoAI',
                          ),
                          style:
                              ElevatedButton
                                  .styleFrom(
                            minimumSize:
                                const Size(
                              0,
                              48,
                            ),
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                    height: 30),
              ],
            ),
          ),

          // ========================================================
          // BOTTOM NAVIGATION
          // ========================================================

          bottomNavigationBar:
              NavigationBar(
            selectedIndex:
                0,
            destinations:
                const [
              NavigationDestination(
                icon: Icon(
                  Icons
                      .home_outlined,
                ),
                selectedIcon:
                    Icon(
                  Icons.home,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.search,
                ),
                label: 'Cari',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons
                      .favorite_border,
                ),
                selectedIcon:
                    Icon(
                  Icons.favorite,
                ),
                label: 'Favorit',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons
                      .add_circle_outline,
                ),
                selectedIcon:
                    Icon(
                  Icons
                      .add_circle,
                ),
                label: 'Jual',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons
                      .person_outline,
                ),
                selectedIcon:
                    Icon(
                  Icons.person,
                ),
                label: 'Profil',
              ),
            ],
            onDestinationSelected:
                (index) {
              if (index ==
                  0) {
                return;
              }

              if (index ==
                  1) {
                _showSearchDialog(
                  context,
                );
                return;
              }

              if (index ==
                  2) {
                _openFavorite(
                  context,
                );
                return;
              }

              if (index ==
                  3) {
                _handleSell(
                  context,
                  user,
                );
                return;
              }

              if (index ==
                  4) {
                _handleProfile(
                  context,
                  user,
                );
              }
            },
          ),
        );
      },
    );
  }
}

// ============================================================================
// USER WELCOME CARD
// ============================================================================

class _UserWelcomeCard
    extends StatelessWidget {
  final User user;
  final VoidCallback onProfile;

  const _UserWelcomeCard({
    required this.user,
    required this.onProfile,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.all(
        16,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.blue.shade50,
        borderRadius:
            BorderRadius.circular(
          14,
        ),
        border:
            Border.all(
          color:
              Colors.blue.shade100,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child:
                FutureBuilder<
                    DocumentSnapshot<
                        Map<String,
                            dynamic>>>(
              future:
                  FirebaseFirestore
                      .instance
                      .collection(
                          'users')
                      .doc(
                        user.uid,
                      )
                      .get(),
              builder:
                  (
                context,
                snapshot,
              ) {
                String nama =
                    'User AutoHub';

                if (snapshot
                        .hasData &&
                    snapshot.data!
                        .exists) {
                  final data =
                      snapshot
                          .data!
                          .data();

                  if (data !=
                          null &&
                      data['nama'] !=
                          null &&
                      data['nama']
                          .toString()
                          .trim()
                          .isNotEmpty) {
                    nama =
                        data['nama']
                            .toString();
                  }
                }

                return Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    const Text(
                      'Selamat datang kembali!',
                      style:
                          TextStyle(
                        fontWeight:
                            FontWeight
                                .bold,
                        fontSize:
                            15,
                      ),
                    ),
                    const SizedBox(
                        height:
                            6),
                    Text(
                      nama,
                      maxLines:
                          1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        fontSize:
                            17,
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),
                    const SizedBox(
                        height:
                            4),
                    Text(
                      user.email ??
                          'User AutoHub',
                      maxLines:
                          1,
                      overflow:
                          TextOverflow
                              .ellipsis,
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
                );
              },
            ),
          ),
          IconButton(
            tooltip:
                'Profil',
            onPressed:
                onProfile,
            icon:
                const Icon(
              Icons
                  .arrow_forward_ios,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CATEGORY ITEM
// ============================================================================

class _CategoryItem
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final Color primary =
        Theme.of(context)
            .colorScheme
            .primary;

    return GestureDetector(
      onTap:
          onTap,
      child: Container(
        width: 80,
        margin:
            const EdgeInsets.only(
          right: 12,
        ),
        child: Column(
          children: [
            AnimatedContainer(
              duration:
                  const Duration(
                milliseconds:
                    200,
              ),
              width:
                  60,
              height:
                  60,
              decoration:
                  BoxDecoration(
                color: selected
                    ? primary
                    : Colors
                        .white,
                borderRadius:
                    BorderRadius
                        .circular(
                  16,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors
                        .black
                        .withValues(
                      alpha:
                          0.05,
                    ),
                    blurRadius:
                        5,
                    offset:
                        const Offset(
                      0,
                      2,
                    ),
                  ),
                ],
              ),
              child:
                  Icon(
                icon,
                color: selected
                    ? Colors
                        .white
                    : primary,
                size:
                    28,
              ),
            ),
            const SizedBox(
                height: 8),
            Text(
              title,
              textAlign:
                  TextAlign
                      .center,
              style:
                  TextStyle(
                fontSize:
                    12,
                fontWeight:
                    selected
                        ? FontWeight
                            .bold
                        : FontWeight
                            .w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// EMPTY VEHICLE
// ============================================================================

class _EmptyVehicleCard
    extends StatelessWidget {
  final bool hasFilter;
  final VoidCallback onReset;
  final VoidCallback onAddCar;

  const _EmptyVehicleCard({
    required this.hasFilter,
    required this.onReset,
    required this.onAddCar,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.all(
        30,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.white,
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors
                .black
                .withValues(
              alpha:
                  0.04,
            ),
            blurRadius:
                8,
            offset:
                const Offset(
              0,
              2,
            ),
          ),
        ],
      ),
      child:
          Column(
        children: [
          Icon(
            hasFilter
                ? Icons
                    .search_off
                : Icons
                    .directions_car_outlined,
            size:
                50,
            color: Colors
                .grey
                .shade400,
          ),
          const SizedBox(
              height: 12),
          Text(
            hasFilter
                ? 'Mobil tidak ditemukan'
                : 'Belum ada mobil',
            style:
                TextStyle(
              fontWeight:
                  FontWeight
                      .bold,
              color: Colors
                  .grey
                  .shade700,
            ),
          ),
          const SizedBox(
              height: 4),
          Text(
            hasFilter
                ? 'Tidak ada mobil yang sesuai dengan pencarian atau kategori.'
                : 'Tambahkan mobil pertama kamu untuk mulai berjualan.',
            textAlign:
                TextAlign
                    .center,
            style:
                TextStyle(
              color: Colors
                  .grey
                  .shade500,
            ),
          ),
          const SizedBox(
              height: 16),
          if (hasFilter)
            OutlinedButton(
              onPressed:
                  onReset,
              child:
                  const Text(
                'Reset Filter',
              ),
            )
          else
            ElevatedButton
                .icon(
              onPressed:
                  onAddCar,
              icon:
                  const Icon(
                Icons.add,
              ),
              label:
                  const Text(
                'Tambah Mobil',
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================================
// CAR CARD
// ============================================================================

class _CarCard
    extends StatelessWidget {
  final String carId;
  final Map<String, dynamic> data;

  const _CarCard({
    required this.carId,
    required this.data,
  });

  Future<void> _toggleFavorite(BuildContext context) async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu untuk menyimpan favorit.'),
        ),
      );
      return;
    }

    final firestore = FirebaseFirestore.instance;
    final favRef = firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(carId);

    try {
      final doc = await favRef.get();
      if (doc.exists) {
        await favRef.delete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dihapus dari favorit')),
          );
        }
      } else {
        await favRef.set({
          'carId': carId,
          'createdAt': FieldValue.serverTimestamp(),
          ...data,
        });
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ditambahkan ke favorit')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui favorit: $e')),
        );
      }
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) { 
    final User? user = FirebaseAuth.instance.currentUser;

    final String merk =
        (data['merk'] ?? '')
            .toString();

    final String model =
        (data['model'] ?? '')
            .toString();

    final String tahun =
        (data['tahun'] ?? '')
            .toString();

    final String harga =
        (data['harga'] ?? '')
            .toString();

    final String kilometer =
        (data['kilometer'] ?? '')
            .toString();

    final String lokasi =
        (data['lokasi'] ?? '')
            .toString();

    final String imageUrl =
        (data['imageUrl'] ?? '')
            .toString();

    final String kategori =
        (data['kategori'] ?? '')
            .toString();

    return Container(
      width:
          double.infinity,
      margin:
          const EdgeInsets.only(
        bottom: 14,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.white,
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors
                .black
                .withValues(
              alpha:
                  0.06,
            ),
            blurRadius:
                8,
            offset:
                const Offset(
              0,
              3,
            ),
          ),
        ],
      ),
      child:
          Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,
        children: [
          // IMAGE & FAVORITE BUTTON
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius
                        .vertical(
                  top:
                      Radius.circular(
                    16,
                  ),
                ),
                child:
                    imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            width:
                                double.infinity,
                            height:
                                190,
                            fit:
                                BoxFit.cover,
                            loadingBuilder:
                                (
                              context,
                              child,
                              progress,
                            ) {
                              if (progress ==
                                  null) {
                                return child;
                              }

                              return Container(
                                height:
                                    190,
                                color: Colors
                                    .grey
                                    .shade100,
                                child:
                                    const Center(
                                  child:
                                      CircularProgressIndicator(),
                                ),
                              );
                            },
                            errorBuilder:
                                (
                              context,
                              error,
                              stackTrace,
                            ) {
                              return _carImagePlaceholder();
                            },
                          )
                        : _carImagePlaceholder(),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: user == null
                    ? Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.favorite_border,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Silakan login terlebih dahulu.'),
                              ),
                            );
                          },
                        ),
                      )
                    : StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .collection('favorites')
                            .doc(carId)
                            .snapshots(),
                        builder: (context, snapshot) {
                          final bool isFavorite =
                              snapshot.hasData && snapshot.data!.exists;

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isFavorite ? Colors.red : Colors.grey,
                              ),
                              onPressed: () => _toggleFavorite(context),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          Padding(
            padding:
                const EdgeInsets.all(
              14,
            ),
            child:
                Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child:
                          Text(
                        '$merk $model'
                            .trim(),
                        maxLines:
                            1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            const TextStyle(
                          fontSize:
                              18,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                    if (kategori
                        .isNotEmpty)
                      Container(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal:
                              8,
                          vertical:
                              4,
                        ),
                        decoration:
                            BoxDecoration(
                          color: Colors
                              .blue
                              .shade50,
                          borderRadius:
                              BorderRadius
                                  .circular(
                            8,
                          ),
                        ),
                        child:
                            Text(
                          kategori,
                          style:
                              TextStyle(
                            fontSize:
                                10,
                            fontWeight:
                                FontWeight
                                    .bold,
                            color: Colors
                                .blue
                                .shade700,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(
                    height:
                        6),

                Text(
                  'Rp $harga',
                  style:
                      const TextStyle(
                    fontSize:
                        17,
                    fontWeight:
                        FontWeight
                            .bold,
                    color:
                        Colors.blue,
                  ),
                ),

                const SizedBox(
                    height:
                        10),

                Wrap(
                  spacing:
                      12,
                  runSpacing:
                      6,
                  children: [
                    if (tahun
                        .isNotEmpty)
                      _CarInfo(
                        icon:
                            Icons
                                .calendar_today,
                        text:
                            tahun,
                      ),
                    if (kilometer
                        .isNotEmpty)
                      _CarInfo(
                        icon:
                            Icons.speed,
                        text:
                            '$kilometer km',
                      ),
                    if (lokasi
                        .isNotEmpty)
                      _CarInfo(
                        icon:
                            Icons
                                .location_on_outlined,
                        text:
                            lokasi,
                      ),
                  ],
                ),

                const SizedBox(
                    height:
                        12),

                SizedBox(
                  width:
                      double.infinity,
                  child:
                      ElevatedButton(
                    onPressed:
                        () {
                      Navigator
                          .push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  CarDetailPage(
                            carId:
                                carId,
                            data: {
                              ...data,
                              'id':
                                  carId,
                            },
                          ),
                        ),
                      );
                    },
                    child:
                        const Text(
                      'Lihat Detail',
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

  Widget _carImagePlaceholder() {
    return Container(
      width:
          double.infinity,
      height:
          190,
      color:
          Colors.grey.shade100,
      child:
          Icon(
        Icons
            .directions_car,
        size:
            70,
        color: Colors
            .grey
            .shade400,
      ),
    );
  }
}

// ============================================================================
// CAR DETAIL PAGE
// ============================================================================

class CarDetailPage
    extends StatefulWidget {
  final String carId;
  final Map<String, dynamic> data;

  const CarDetailPage({
    super.key,
    required this.carId,
    required this.data,
  });

  @override
  State<CarDetailPage>
      createState() =>
          _CarDetailPageState();
}

class _CarDetailPageState
    extends State<CarDetailPage> {
  final FirebaseFirestore
      _firestore =
      FirebaseFirestore.instance;

  bool _loading = true;
  bool _openingChat = false;

  late Map<String, dynamic>
      _car;

  @override
  void initState() {
    super.initState();

    _car =
        Map<String, dynamic>.from(
      widget.data,
    );

    _car['id'] =
        widget.carId;

    _loadCar();
  }

  // ============================================================
  // LOAD MOBIL
  // ============================================================

  Future<void> _loadCar() async {
    try {
      final DocumentSnapshot<
              Map<String, dynamic>>
          snapshot =
          await _firestore
              .collection(
                'cars',
              )
              .doc(
                widget.carId,
              )
              .get();

      if (snapshot.exists &&
          snapshot.data() !=
              null) {
        if (!mounted) {
          return;
        }

        setState(() {
          _car = {
            ...snapshot
                .data()!,
            'id':
                snapshot.id,
          };
        });
      }
    } catch (_) {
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
  // ============================================================

  Future<void> _contactSeller() async {
    if (_openingChat) {
      return;
    }

    final User? currentUser =
        FirebaseAuth
            .instance
            .currentUser;

    if (currentUser ==
        null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan login terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    final String userId =
        (_car['userId'] ??
                _car['sellerId'] ??
                '')
            .toString()
            .trim();

    if (userId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Data penjual tidak ditemukan.',
          ),
        ),
      );
      return;
    }

    if (currentUser.uid ==
        userId) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Kamu tidak dapat menghubungi mobil milik sendiri.',
          ),
        ),
      );
      return;
    }

    String sellerName =
        (_car['sellerName'] ??
                '')
            .toString()
            .trim();

    if (sellerName.isEmpty) {
      try {
        final sellerSnapshot =
            await _firestore
                .collection(
                  'users',
                )
                .doc(
                  userId,
                )
                .get();

        final sellerData =
            sellerSnapshot
                .data();

        sellerName =
            (sellerData?['nama'] ??
                    sellerData?['name'] ??
                    'Penjual AutoHub')
                .toString()
                .trim();
      } catch (_) {
        sellerName =
            'Penjual AutoHub';
      }
    }

    if (sellerName.isEmpty) {
      sellerName =
          'Penjual AutoHub';
    }

    final String merk =
        (_car['merk'] ??
                '')
            .toString()
            .trim();

    final String model =
        (_car['model'] ??
                '')
            .toString()
            .trim();

    final String carTitle =
        '$merk $model'
                .trim()
                .isEmpty
            ? 'Mobil AutoHub'
            : '$merk $model'
                .trim();

    try {
      setState(() {
        _openingChat = true;
      });

      final String chatId =
          await ChatServiceCreate(
        sellerId:
            userId,
        sellerName:
            sellerName,
        carId:
            widget.carId,
        carTitle:
            carTitle,
      );

      if (!mounted) {
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ChatPage(
            chatId:
                chatId,
            sellerName:
                sellerName,
            carTitle:
                carTitle,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal membuka chat: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _openingChat =
              false;
        });
      }
    }
  }

  // ============================================================
  // DETAIL
  // ============================================================

  String _value(
    String key, {
    String fallback = '-',
  }) {
    final dynamic value =
        _car[key];

    if (value == null) {
      return fallback;
    }

    final String text =
        value.toString().trim();

    return text.isEmpty
        ? fallback
        : text;
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_loading) {
      return Scaffold(
        appBar:
            AppBar(
          title:
              const Text(
            'Detail Mobil',
          ),
        ),
        body:
            const Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    final String merk =
        _value(
      'merk',
      fallback:
          'Mobil',
    );

    final String model =
        _value(
      'model',
      fallback:
          '',
    );

    final String title =
        '$merk $model'
            .trim();

    final String imageUrl =
        _value(
      'imageUrl',
      fallback:
          '',
    );

    final String tahun =
        _value(
      'tahun',
    );

    final String harga =
        _value(
      'harga',
    );

    final String kilometer =
        _value(
      'kilometer',
    );

    final String kategori =
        _value(
      'kategori',
    );

    final String transmisi =
        _value(
      'transmisi',
    );

    final String bahanBakar =
        _value(
      'bahanBakar',
    );

    final String kondisi =
        _value(
      'kondisi',
    );

    final String lokasi =
        _value(
      'lokasi',
    );

    final String deskripsi =
        _value(
      'deskripsi',
      fallback:
          'Tidak ada deskripsi.',
    );

    final String sellerId =
        (_car['userId'] ??
                '')
            .toString();

    final String sellerName =
        (_car['sellerName'] ??
                'Penjual AutoHub')
            .toString();

    return Scaffold(
      backgroundColor:
          Colors.grey.shade50,

      appBar:
          AppBar(
        title:
            const Text(
          'Detail Mobil',
          style:
              TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),

      body:
          SingleChildScrollView(
        child:
            Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,
          children: [
            // IMAGE
            imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    width:
                        double.infinity,
                    height:
                        280,
                    fit: BoxFit
                        .cover,
                    loadingBuilder:
                        (
                      context,
                      child,
                      progress,
                    ) {
                      if (progress ==
                          null) {
                        return child;
                      }

                      return Container(
                        width:
                            double.infinity,
                        height:
                            280,
                        color: Colors
                            .grey
                            .shade100,
                        child:
                            const Center(
                          child:
                              CircularProgressIndicator(),
                        ),
                      );
                    },
                    errorBuilder:
                        (
                      context,
                      error,
                      stackTrace,
                    ) {
                      return _detailImagePlaceholder();
                    },
                  )
                : _detailImagePlaceholder(),

            Padding(
              padding:
                  const EdgeInsets
                      .all(
                20,
              ),
              child:
                  Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Text(
                    title.isEmpty
                        ? 'Mobil AutoHub'
                        : title,
                    style:
                        const TextStyle(
                      fontSize:
                          25,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                      height:
                          8),

                  Row(
                    children: [
                      Icon(
                        Icons
                            .location_on_outlined,
                        size:
                            18,
                        color: Colors
                            .grey
                            .shade600,
                      ),
                      const SizedBox(
                          width:
                              5),
                      Expanded(
                        child:
                            Text(
                          lokasi,
                          style:
                              TextStyle(
                            color: Colors
                                .grey
                                .shade600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height:
                          10),

                  Text(
                    'Rp $harga',
                    style:
                        const TextStyle(
                      fontSize:
                          23,
                      fontWeight:
                          FontWeight
                              .bold,
                      color:
                          Colors
                              .blue,
                    ),
                  ),

                  const SizedBox(
                      height:
                          24),

                  const Text(
                    'Spesifikasi',
                    style:
                        TextStyle(
                      fontSize:
                          19,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                      height:
                          12),

                  _DetailInfo(
                    icon: Icons
                        .calendar_today,
                    title:
                        'Tahun',
                    value:
                        tahun,
                  ),

                  _DetailInfo(
                    icon:
                        Icons.speed,
                    title:
                        'Kilometer',
                    value:
                        '$kilometer km',
                  ),

                  _DetailInfo(
                    icon: Icons
                        .category_outlined,
                    title:
                        'Kategori',
                    value:
                        kategori,
                  ),

                  _DetailInfo(
                    icon:
                        Icons.settings,
                    title:
                        'Transmisi',
                    value:
                        transmisi,
                  ),

                  _DetailInfo(
                    icon: Icons
                        .local_gas_station,
                    title:
                        'Bahan Bakar',
                    value:
                        bahanBakar,
                  ),

                  _DetailInfo(
                    icon:
                        Icons.verified,
                    title:
                        'Kondisi',
                    value:
                        kondisi,
                  ),

                  const SizedBox(
                      height:
                          20),

                  const Text(
                    'Deskripsi',
                    style:
                        TextStyle(
                      fontSize:
                          19,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                      height:
                          10),

                  Container(
                    width:
                        double.infinity,
                    padding:
                        const EdgeInsets
                            .all(
                      16,
                    ),
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white,
                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
                      border:
                          Border.all(
                        color: Colors
                            .grey
                            .shade200,
                      ),
                    ),
                    child:
                        Text(
                      deskripsi,
                      style:
                          const TextStyle(
                        fontSize:
                            14,
                        height:
                            1.5,
                      ),
                    ),
                  ),

                  const SizedBox(
                      height:
                          22),

                  const Text(
                    'Penjual',
                    style:
                        TextStyle(
                      fontSize:
                          19,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                      height:
                          10),

                  _SellerCard(
                    userId:
                        sellerId,
                    sellerName:
                        sellerName,
                  ),

                  const SizedBox(
                      height:
                          18),

                  SizedBox(
                    width:
                        double.infinity,
                    height:
                        54,
                    child:
                        ElevatedButton
                            .icon(
                      onPressed:
                          _openingChat
                              ? null
                              : _contactSeller,
                      icon:
                          _openingChat
                              ? const SizedBox(
                                  width:
                                      20,
                                  height:
                                      20,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth:
                                        2.5,
                                    color:
                                        Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons
                                      .chat_outlined,
                                ),
                      label:
                          Text(
                        _openingChat
                            ? 'Membuka Chat...'
                            : 'Hubungi Penjual',
                        style:
                            const TextStyle(
                          fontSize:
                              16,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                      style:
                          ElevatedButton
                              .styleFrom(
                        backgroundColor:
                            Colors.blue,
                        foregroundColor:
                            Colors.white,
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

                  const SizedBox(
                      height:
                          30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailImagePlaceholder() {
    return Container(
      width:
          double.infinity,
      height:
          280,
      color:
          Colors.grey.shade200,
      child:
          Icon(
        Icons
            .directions_car,
        size:
            90,
        color: Colors
            .grey
            .shade400,
      ),
    );
  }
}

// ============================================================================
// CHAT CREATOR
// ============================================================================

Future<String> ChatServiceCreate({
  required String sellerId,
  required String sellerName,
  required String carId,
  required String carTitle,
}) async {
  final FirebaseAuth auth =
      FirebaseAuth.instance;

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final User? user =
      auth.currentUser;

  if (user == null) {
    throw Exception(
      'Silakan login terlebih dahulu.',
    );
  }

  if (sellerId.isEmpty) {
    throw Exception(
      'ID penjual tidak ditemukan.',
    );
  }

  if (carId.isEmpty) {
    throw Exception(
      'ID mobil tidak ditemukan.',
    );
  }

  if (user.uid == sellerId) {
    throw Exception(
      'Kamu tidak dapat menghubungi mobil milik sendiri.',
    );
  }

  String chatId;

  if (user.uid.compareTo(
        sellerId,
      ) <
      0) {
    chatId =
        '${user.uid}_${sellerId}_$carId';
  } else {
    chatId =
        '${sellerId}_${user.uid}_$carId';
  }

  final DocumentReference<
          Map<String, dynamic>>
      chatRef =
      firestore
          .collection(
            'chats',
          )
          .doc(
            chatId,
          );

  final DocumentSnapshot<
          Map<String, dynamic>>
      chat =
      await chatRef.get();

  if (!chat.exists) {
    await chatRef.set({
      'buyerId':
          user.uid,
      'sellerId':
          sellerId,
      'sellerName':
          sellerName,
      'carId':
          carId,
      'carTitle':
          carTitle,
      'lastMessage':
          '',
      'createdAt':
          FieldValue
              .serverTimestamp(),
      'updatedAt':
          FieldValue
              .serverTimestamp(),
    });
  }

  return chatId;
}

// ============================================================================
// SELLER CARD
// ============================================================================

class _SellerCard
    extends StatelessWidget {
  final String userId;
  final String sellerName;

  const _SellerCard({
    required this.userId,
    required this.sellerName,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    if (userId.isEmpty) {
      return _fallback();
    }

    return FutureBuilder<
        DocumentSnapshot<
            Map<String,
                dynamic>>>(
      future:
          FirebaseFirestore
              .instance
              .collection(
                'users',
              )
              .doc(
                userId,
              )
              .get(),
      builder:
          (
        context,
        snapshot,
      ) {
        String nama =
            sellerName.isEmpty
                ? 'Penjual AutoHub'
                : sellerName;

        String email =
            '';

        if (snapshot.hasData &&
            snapshot.data!
                .exists) {
          final data =
              snapshot.data!
                  .data();

          if (data !=
              null) {
            if (data['nama'] !=
                    null &&
                data['nama']
                    .toString()
                    .trim()
                    .isNotEmpty) {
              nama = data['nama']
                  .toString();
            }

            if (data['email'] !=
                    null &&
                data['email']
                    .toString()
                    .trim()
                    .isNotEmpty) {
              email = data['email']
                  .toString();
            }
          }
        }

        return Container(
          width:
              double.infinity,
          padding:
              const EdgeInsets
                  .all(
            16,
          ),
          decoration:
              BoxDecoration(
            color:
                Colors.white,
            borderRadius:
                BorderRadius
                    .circular(
              14,
            ),
            border:
                Border.all(
              color: Colors
                  .grey
                  .shade200,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius:
                    25,
                backgroundColor:
                    Colors
                        .blue
                        .shade50,
                child:
                    const Icon(
                  Icons.person,
                  color:
                      Colors.blue,
                ),
              ),
              const SizedBox(
                  width:
                      12),
              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      nama,
                      style:
                          const TextStyle(
                        fontSize:
                            16,
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),
                    if (email
                        .isNotEmpty) ...[
                      const SizedBox(
                          height:
                              4),
                      Text(
                        email,
                        style:
                            TextStyle(
                          fontSize:
                              12,
                          color: Colors
                              .grey
                              .shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _fallback() {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.all(
        16,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.white,
        borderRadius:
            BorderRadius.circular(
          14,
        ),
      ),
      child:
          const Row(
        children: [
          CircleAvatar(
            child:
                Icon(Icons.person),
          ),
          SizedBox(
              width:
                  12),
          Text(
            'Penjual AutoHub',
            style:
                TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DETAIL INFO
// ============================================================================

class _DetailInfo
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailInfo({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom:
            10,
      ),
      padding:
          const EdgeInsets.all(
        14,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.white,
        borderRadius:
            BorderRadius.circular(
          12,
        ),
        border:
            Border.all(
          color: Colors
              .grey
              .shade200,
        ),
      ),
      child:
          Row(
        children: [
          Icon(
            icon,
            color:
                Colors.blue,
          ),
          const SizedBox(
              width:
                  12),
          Expanded(
            child:
                Text(
              title,
              style:
                  TextStyle(
                color: Colors
                    .grey
                    .shade600,
              ),
            ),
          ),
          Text(
            value.isEmpty
                ? '-'
                : value,
            style:
                const TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CAR INFO
// ============================================================================

class _CarInfo
    extends StatelessWidget {
  final IconData icon;
  final String text;

  const _CarInfo({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Row(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        Icon(
          icon,
          size:
              15,
          color: Colors
              .grey
              .shade600,
        ),
        const SizedBox(
            width:
                4),
        Text(
          text,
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
    );
  }
}

// ============================================================================
// CHAT LIST PAGE
// ============================================================================

class ChatListPage
    extends StatelessWidget {
  const ChatListPage({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final User? user =
        FirebaseAuth
            .instance
            .currentUser;

    if (user == null) {
      return Scaffold(
        appBar:
            AppBar(
          title:
              const Text(
            'Chat',
          ),
        ),
        body:
            const Center(
          child:
              Text(
            'Silakan login terlebih dahulu.',
          ),
        ),
      );
    }

    final Stream<
            QuerySnapshot<
                Map<String,
                    dynamic>>>
        buyerChats =
        FirebaseFirestore
            .instance
            .collection(
              'chats',
            )
            .where(
              'buyerId',
              isEqualTo:
                  user.uid,
            )
            .snapshots();

    final Stream<
            QuerySnapshot<
                Map<String,
                    dynamic>>>
        sellerChats =
        FirebaseFirestore
            .instance
            .collection(
              'chats',
            )
            .where(
              'sellerId',
              isEqualTo:
                  user.uid,
            )
            .snapshots();

    return Scaffold(
      appBar:
          AppBar(
        title:
            const Text(
          'Chat AutoHub',
          style:
              TextStyle(
            fontWeight:
                FontWeight
                    .bold,
          ),
        ),
      ),
      body:
          StreamBuilder<
              QuerySnapshot<
                  Map<String,
                      dynamic>>>(
        stream:
            buyerChats,
        builder:
            (
          context,
          buyerSnapshot,
        ) {
          if (buyerSnapshot
              .hasError) {
            return _chatError(
              buyerSnapshot.error,
            );
          }

          if (buyerSnapshot
                  .connectionState ==
              ConnectionState
                  .waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          return StreamBuilder<
              QuerySnapshot<
                  Map<String,
                      dynamic>>>(
            stream:
                sellerChats,
            builder:
                (
              context,
              sellerSnapshot,
            ) {
              if (sellerSnapshot
                  .hasError) {
                return _chatError(
                  sellerSnapshot.error,
                );
              }

              if (sellerSnapshot
                      .connectionState ==
                  ConnectionState
                      .waiting) {
                return const Center(
                  child:
                      CircularProgressIndicator(),
                );
              }

              final Map<
                      String,
                      QueryDocumentSnapshot<
                          Map<String,
                              dynamic>>>
                  allChats =
                  {};

              for (final doc
                  in buyerSnapshot
                          .data
                          ?.docs ??
                      []) {
                allChats[
                    doc.id] =
                    doc;
              }

              for (final doc
                  in sellerSnapshot
                          .data
                          ?.docs ??
                      []) {
                allChats[
                    doc.id] =
                    doc;
              }

              final List<
                      QueryDocumentSnapshot<
                          Map<String,
                              dynamic>>>
                  chats =
                  allChats.values
                      .toList();

              chats.sort(
                (
                  a,
                  b,
                ) {
                  final Timestamp?
                      aTime =
                      a.data()[
                          'updatedAt'] as Timestamp?;

                  final Timestamp?
                      bTime =
                      b.data()[
                          'updatedAt'] as Timestamp?;

                  if (aTime ==
                          null &&
                      bTime ==
                          null) {
                    return 0;
                  }

                  if (aTime ==
                      null) {
                    return 1;
                  }

                  if (bTime ==
                      null) {
                    return -1;
                  }

                  return bTime
                      .compareTo(
                    aTime,
                  );
                },
              );

              if (chats.isEmpty) {
                return _emptyChat(
                  context,
                );
              }

              return ListView
                  .separated(
                padding:
                    const EdgeInsets
                        .all(
                  16,
                ),
                itemCount:
                    chats.length,
                separatorBuilder:
                    (
                  context,
                  index,
                ) =>
                        const SizedBox(
                  height:
                      10,
                ),
                itemBuilder:
                    (
                  context,
                  index,
                ) {
                  final Map<
                          String,
                          dynamic>
                      data =
                      chats[index]
                          .data();

                  final bool
                      isBuyer =
                      data[
                              'buyerId'] ==
                          user.uid;

                  final String
                      carTitle =
                      (data[
                                  'carTitle'] ??
                              'Mobil AutoHub')
                          .toString();

                  final String
                      sellerName =
                      isBuyer
                          ? (data[
                                      'sellerName'] ??
                                  'Penjual AutoHub')
                              .toString()
                          : 'Pembeli';

                  final String
                      lastMessage =
                      (data[
                                  'lastMessage'] ??
                              '')
                          .toString();

                  return _ChatListTile(
                    sellerName:
                        sellerName,
                    carTitle:
                        carTitle,
                    lastMessage:
                        lastMessage,
                    onTap:
                        () {
                      Navigator
                          .push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  ChatPage(
                            chatId:
                                chats[index]
                                    .id,
                            sellerName:
                                sellerName,
                            carTitle:
                                carTitle,
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _chatError(
    Object? error,
  ) {
    return Center(
      child:
          Padding(
        padding:
            const EdgeInsets
                .all(
          20,
        ),
        child:
            Text(
          'Gagal memuat chat:\n\n$error',
          textAlign:
              TextAlign
                  .center,
        ),
      ),
    );
  }

  Widget _emptyChat(
    BuildContext context,
  ) {
    return Center(
      child:
          Padding(
        padding:
            const EdgeInsets
                .all(
          30,
        ),
        child:
            Column(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,
          children: [
            Icon(
              Icons
                  .chat_bubble_outline,
              size:
                  70,
              color: Colors
                  .grey
                  .shade400,
            ),
            const SizedBox(
                height:
                    15),
            const Text(
              'Belum ada chat',
              style:
                  TextStyle(
                fontSize:
                    20,
                fontWeight:
                    FontWeight
                        .bold,
              ),
            ),
            const SizedBox(
                height:
                    8),
            Text(
              'Buka detail mobil dan tekan Hubungi Penjual untuk memulai percakapan.',
              textAlign:
                  TextAlign
                      .center,
              style:
                  TextStyle(
                color: Colors
                    .grey
                    .shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CHAT LIST TILE
// ============================================================================

class _ChatListTile
    extends StatelessWidget {
  final String sellerName;
  final String carTitle;
  final String lastMessage;
  final VoidCallback onTap;

  const _ChatListTile({
    required this.sellerName,
    required this.carTitle,
    required this.lastMessage,
    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Material(
      color:
          Colors.white,
      borderRadius:
          BorderRadius.circular(
        16,
      ),
      child:
          InkWell(
        onTap:
            onTap,
        borderRadius:
            BorderRadius
                .circular(
          16,
        ),
        child:
            Padding(
          padding:
              const EdgeInsets
                  .all(
            14,
          ),
          child:
              Row(
            children: [
              CircleAvatar(
                radius:
                    27,
                backgroundColor:
                    Colors
                        .blue
                        .shade50,
                child:
                    const Icon(
                  Icons
                      .person,
                  color:
                      Colors.blue,
                ),
              ),
              const SizedBox(
                  width:
                      12),
              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      sellerName,
                      style:
                          const TextStyle(
                        fontSize:
                            16,
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),
                    const SizedBox(
                        height:
                            3),
                    Text(
                      carTitle,
                      style:
                          TextStyle(
                        fontSize:
                            12,
                        color: Colors
                            .grey
                            .shade600,
                      ),
                    ),
                    if (lastMessage
                        .isNotEmpty) ...[
                      const SizedBox(
                          height:
                              5),
                      Text(
                        lastMessage,
                        maxLines:
                            1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            TextStyle(
                          fontSize:
                              13,
                          color: Colors
                              .grey
                              .shade700,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(
                          height:
                              5),
                      Text(
                        'Belum ada pesan',
                        style:
                            TextStyle(
                          fontSize:
                              13,
                          color: Colors
                              .grey
                              .shade500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons
                    .arrow_forward_ios,
                size:
                    16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// NOTIFICATIONS PAGE
// ============================================================================

class NotificationsPage
    extends StatelessWidget {
  const NotificationsPage({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final User? user =
        FirebaseAuth
            .instance
            .currentUser;

    if (user == null) {
      return Scaffold(
        appBar:
            AppBar(
          title:
              const Text(
            'Notifikasi',
          ),
        ),
        body:
            const Center(
          child:
              Text(
            'Silakan login terlebih dahulu.',
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor:
          Colors.grey.shade50,
      appBar:
          AppBar(
        title:
            const Text(
          'Notifikasi',
          style:
              TextStyle(
            fontWeight:
                FontWeight
                    .bold,
          ),
        ),
      ),
      body:
          StreamBuilder<
              QuerySnapshot<
                  Map<String,
                      dynamic>>>(
        stream:
            FirebaseFirestore
                .instance
                .collection(
                  'notifications',
                )
                .where(
                  'userId',
                  isEqualTo:
                      user.uid,
                )
                .snapshots(),
        builder:
            (
          context,
          snapshot,
        ) {
          if (snapshot
              .hasError) {
            return Center(
              child:
                  Padding(
                padding:
                    const EdgeInsets
                        .all(
                  20,
                ),
                child:
                    Text(
                  'Gagal memuat notifikasi:\n\n${snapshot.error}',
                  textAlign:
                      TextAlign
                          .center,
                ),
              ),
            );
          }

          if (snapshot
                  .connectionState ==
              ConnectionState
                  .waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final docs =
              snapshot.data
                      ?.docs ??
                  [];

          if (docs
              .isEmpty) {
            return _emptyNotification();
          }

          docs.sort(
            (
              a,
              b,
            ) {
              final Timestamp?
                  aTime =
                  a.data()[
                      'createdAt'] as Timestamp?;

              final Timestamp?
                  bTime =
                  b.data()[
                      'createdAt'] as Timestamp?;

              if (aTime ==
                      null &&
                  bTime ==
                      null) {
                return 0;
              }

              if (aTime ==
                  null) {
                return 1;
              }

              if (bTime ==
                  null) {
                return -1;
              }

              return bTime
                  .compareTo(
                aTime,
              );
            },
          );

          return ListView
              .separated(
            padding:
                const EdgeInsets
                    .all(
              16,
            ),
            itemCount:
                docs.length,
            separatorBuilder:
                (
              context,
              index,
            ) =>
                    const SizedBox(
              height:
                  10,
            ),
            itemBuilder:
                (
              context,
              index,
            ) {
              final data =
                  docs[index]
                      .data();

              final String
                  title =
                  (data[
                              'title'] ??
                          'Notifikasi')
                      .toString();

              final String
                  message =
                  (data[
                              'message'] ??
                          data[
                              'body'] ??
                          '')
                      .toString();

              final bool
                  isRead =
                  data[
                          'read'] ==
                      true;

              return Container(
                padding:
                    const EdgeInsets
                        .all(
                  15,
                ),
                decoration:
                    BoxDecoration(
                  color: isRead
                      ? Colors
                          .white
                      : Colors
                          .blue
                          .shade50,
                  borderRadius:
                      BorderRadius
                          .circular(
                    16,
                  ),
                  border:
                      Border.all(
                    color: isRead
                        ? Colors
                            .grey
                            .shade200
                        : Colors
                            .blue
                            .shade100,
                  ),
                ),
                child:
                    Row(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    CircleAvatar(
                      backgroundColor:
                          Colors
                              .blue
                              .shade50,
                      child:
                          const Icon(
                        Icons
                            .notifications_outlined,
                        color:
                            Colors
                                .blue,
                      ),
                    ),
                    const SizedBox(
                        width:
                            12),
                    Expanded(
                      child:
                          Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          Text(
                            title,
                            style:
                                const TextStyle(
                              fontSize:
                                  15,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                          if (message
                              .isNotEmpty) ...[
                            const SizedBox(
                                height:
                                    5),
                            Text(
                              message,
                              style:
                                  TextStyle(
                                fontSize:
                                    13,
                                color:
                                    Colors
                                        .grey
                                        .shade700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyNotification() {
    return Center(
      child:
          Padding(
        padding:
            const EdgeInsets
                .all(
          30,
        ),
        child:
            Column(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,
          children: [
            Icon(
              Icons
                  .notifications_none,
              size:
                  70,
              color: Colors
                  .grey
                  .shade400,
            ),
            const SizedBox(
                height:
                    15),
            const Text(
              'Belum ada notifikasi',
              style:
                  TextStyle(
                fontSize:
                    20,
                fontWeight:
                    FontWeight
                        .bold,
              ),
            ),
            const SizedBox(
                height:
                    8),
            Text(
              'Notifikasi dari aktivitas AutoHub akan muncul di sini.',
              textAlign:
                  TextAlign
                      .center,
              style:
                  TextStyle(
                color: Colors
                    .grey
                    .shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}