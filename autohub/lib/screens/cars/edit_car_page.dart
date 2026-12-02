import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/car_service.dart';

class EditCarPage extends StatefulWidget {
  final Map<String, dynamic> car;

  const EditCarPage({
    super.key,
    required this.car,
  });

  @override
  State<EditCarPage> createState() =>
      _EditCarPageState();
}

class _EditCarPageState extends State<EditCarPage> {
  final CarService _carService = CarService();

  final ImagePicker _picker = ImagePicker();

  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  // ============================================================
  // CONTROLLER
  // ============================================================

  late final TextEditingController _merkController;
  late final TextEditingController _modelController;
  late final TextEditingController _tahunController;
  late final TextEditingController _hargaController;
  late final TextEditingController _kilometerController;
  late final TextEditingController _lokasiController;
  late final TextEditingController _deskripsiController;

  // ============================================================
  // VARIABLE
  // ============================================================

  String _kategori = 'SUV';
  String _transmisi = 'Manual';
  String _bahanBakar = 'Bensin';
  String _kondisi = 'Bekas';

  File? _newImageFile;

  bool _isSaving = false;

  // ============================================================
  // PILIHAN DROPDOWN
  // ============================================================

  static const List<String> _categoryItems = [
    'Sedan',
    'SUV',
    'MPV',
    'Hatchback',
    'Pickup',
    'Coupe',
    'Convertible',
    'Electric',
  ];

  static const List<String> _transmissionItems = [
    'Manual',
    'Automatic',
    'CVT',
    'DCT',
  ];

  static const List<String> _fuelItems = [
    'Bensin',
    'Diesel',
    'Hybrid',
    'Listrik',
  ];

  static const List<String> _conditionItems = [
    'Baru',
    'Bekas',
  ];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _merkController = TextEditingController(
      text: _value('merk'),
    );

    _modelController = TextEditingController(
      text: _value('model'),
    );

    _tahunController = TextEditingController(
      text: _value('tahun'),
    );

    _hargaController = TextEditingController(
      text: _value('harga'),
    );

    _kilometerController = TextEditingController(
      text: _value('kilometer'),
    );

    _lokasiController = TextEditingController(
      text: _value('lokasi'),
    );

    _deskripsiController = TextEditingController(
      text: _value('deskripsi'),
    );

    _kategori = _value(
      'kategori',
      fallback: 'SUV',
    );

    _transmisi = _value(
      'transmisi',
      fallback: 'Manual',
    );

    _bahanBakar = _value(
      'bahanBakar',
      fallback: 'Bensin',
    );

    _kondisi = _value(
      'kondisi',
      fallback: 'Bekas',
    );

    // Pastikan value dropdown valid
    if (!_categoryItems.contains(_kategori)) {
      _kategori = 'SUV';
    }

    if (!_transmissionItems.contains(_transmisi)) {
      _transmisi = 'Manual';
    }

    if (!_fuelItems.contains(_bahanBakar)) {
      _bahanBakar = 'Bensin';
    }

    if (!_conditionItems.contains(_kondisi)) {
      _kondisi = 'Bekas';
    }
  }

  // ============================================================
  // AMBIL DATA
  // ============================================================

  String _value(
    String key, {
    String fallback = '',
  }) {
    final dynamic value = widget.car[key];

    if (value == null ||
        value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _merkController.dispose();
    _modelController.dispose();
    _tahunController.dispose();
    _hargaController.dispose();
    _kilometerController.dispose();
    _lokasiController.dispose();
    _deskripsiController.dispose();

    super.dispose();
  }

  // ============================================================
  // PILIH FOTO BARU
  // ============================================================

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile =
          await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (pickedFile == null) {
        return;
      }

      setState(() {
        _newImageFile = File(
          pickedFile.path,
        );
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memilih gambar:\n$e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // SIMPAN PERUBAHAN
  // ============================================================

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final String carId = _value(
      'id',
      fallback: '',
    );

    if (carId.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'ID mobil tidak tersedia.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      await _carService.updateCar(
        carId: carId,
        merk: _merkController.text.trim(),
        model: _modelController.text.trim(),
        tahun: _tahunController.text.trim(),
        harga: _hargaController.text.trim(),
        kilometer: _kilometerController.text.trim(),
        kategori: _kategori,
        transmisi: _transmisi,
        bahanBakar: _bahanBakar,
        kondisi: _kondisi,
        lokasi: _lokasiController.text.trim(),
        deskripsi: _deskripsiController.text.trim(),
        newImageFile: _newImageFile,
        oldImageUrl: _value(
          'imageUrl',
          fallback: '',
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Data mobil berhasil diperbarui.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memperbarui mobil:\n$e',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(
            seconds: 5,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType =
        TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 16,
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: (value) {
          if (value == null ||
              value.trim().isEmpty) {
            return '$label wajib diisi';
          }

          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
          enabledBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          focusedBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
            borderSide:
                const BorderSide(
              color: Colors.blue,
              width: 2,
            ),
          ),
          errorBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
            borderSide:
                const BorderSide(
              color: Colors.red,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // DROPDOWN
  // ============================================================

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 16,
      ),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
          enabledBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          focusedBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
            borderSide:
                const BorderSide(
              color: Colors.blue,
              width: 2,
            ),
          ),
        ),
        items: items.map(
          (item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          },
        ).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ============================================================
  // FOTO
  // ============================================================

  Widget _buildImage() {
    // Foto baru
    if (_newImageFile != null) {
      return ClipRRect(
        borderRadius:
            BorderRadius.circular(18),
        child: Image.file(
          _newImageFile!,
          width: double.infinity,
          height: 230,
          fit: BoxFit.cover,
        ),
      );
    }

    // Foto lama dari Cloudinary
    final String oldImageUrl =
        _value(
      'imageUrl',
      fallback: '',
    );

    if (oldImageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius:
            BorderRadius.circular(18),
        child: Image.network(
          oldImageUrl,
          width: double.infinity,
          height: 230,
          fit: BoxFit.cover,
          errorBuilder: (
            context,
            error,
            stackTrace,
          ) {
            return _imagePlaceholder();
          },
        ),
      );
    }

    return _imagePlaceholder();
  }

  // ============================================================
  // PLACEHOLDER FOTO
  // ============================================================

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 230,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.directions_car,
          size: 70,
          color: Colors.grey,
        ),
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
          'Edit Mobil',
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),

      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // ==================================================
              // FOTO
              // ==================================================

              const Text(
                'Foto Kendaraan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              _buildImage(),

              const SizedBox(
                height: 12,
              ),

              SizedBox(
                width: double.infinity,
                height: 46,
                child:
                    OutlinedButton.icon(
                  onPressed:
                      _pickImage,
                  icon: const Icon(
                    Icons
                        .photo_camera_outlined,
                  ),
                  label: const Text(
                    'Ganti Foto',
                  ),
                  style:
                      OutlinedButton.styleFrom(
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
                height: 28,
              ),

              // ==================================================
              // INFORMASI MOBIL
              // ==================================================

              const Text(
                'Informasi Mobil',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              _buildTextField(
                controller:
                    _merkController,
                label: 'Merek Mobil',
                hint:
                    'Contoh: Toyota',
                icon: Icons
                    .directions_car_outlined,
              ),

              _buildTextField(
                controller:
                    _modelController,
                label: 'Model Mobil',
                hint:
                    'Contoh: Avanza',
                icon:
                    Icons.car_rental,
              ),

              _buildTextField(
                controller:
                    _tahunController,
                label: 'Tahun',
                hint:
                    'Contoh: 2022',
                icon: Icons
                    .calendar_today_outlined,
                keyboardType:
                    TextInputType.number,
              ),

              _buildTextField(
                controller:
                    _hargaController,
                label: 'Harga',
                hint:
                    'Contoh: 185000000',
                icon: Icons
                    .payments_outlined,
                keyboardType:
                    TextInputType.number,
              ),

              _buildTextField(
                controller:
                    _kilometerController,
                label: 'Kilometer',
                hint:
                    'Contoh: 45000',
                icon: Icons.speed,
                keyboardType:
                    TextInputType.number,
              ),

              // ==================================================
              // KATEGORI
              // ==================================================

              _buildDropdown(
                label: 'Kategori Mobil',
                icon:
                    Icons.category_outlined,
                value: _kategori,
                items:
                    _categoryItems,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    _kategori =
                        value;
                  });
                },
              ),

              const SizedBox(
                height: 10,
              ),

              // ==================================================
              // SPESIFIKASI
              // ==================================================

              const Text(
                'Spesifikasi',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              _buildDropdown(
                label: 'Transmisi',
                icon:
                    Icons.settings_outlined,
                value: _transmisi,
                items:
                    _transmissionItems,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    _transmisi =
                        value;
                  });
                },
              ),

              _buildDropdown(
                label: 'Bahan Bakar',
                icon: Icons
                    .local_gas_station_outlined,
                value: _bahanBakar,
                items:
                    _fuelItems,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    _bahanBakar =
                        value;
                  });
                },
              ),

              _buildDropdown(
                label: 'Kondisi',
                icon:
                    Icons.verified_outlined,
                value: _kondisi,
                items:
                    _conditionItems,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    _kondisi =
                        value;
                  });
                },
              ),

              const SizedBox(
                height: 10,
              ),

              // ==================================================
              // LOKASI
              // ==================================================

              const Text(
                'Lokasi Penjualan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              _buildTextField(
                controller:
                    _lokasiController,
                label: 'Lokasi',
                hint:
                    'Contoh: Balige, Sumatera Utara',
                icon: Icons
                    .location_on_outlined,
              ),

              const SizedBox(
                height: 10,
              ),

              // ==================================================
              // DESKRIPSI
              // ==================================================

              const Text(
                'Deskripsi Mobil',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              _buildTextField(
                controller:
                    _deskripsiController,
                label: 'Deskripsi',
                hint:
                    'Contoh: Kondisi sangat baik, mesin terawat...',
                icon: Icons
                    .description_outlined,
                maxLines: 5,
              ),

              const SizedBox(
                height: 24,
              ),

              // ==================================================
              // INFO
              // ==================================================

              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.all(
                  15,
                ),
                decoration:
                    BoxDecoration(
                  color:
                      Colors.blue.shade50,
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                  border: Border.all(
                    color:
                        Colors.blue.shade100,
                  ),
                ),
                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors
                          .blue.shade700,
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child: Text(
                        'Perubahan akan langsung disimpan ke data mobil kamu.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors
                              .blue.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              // ==================================================
              // TOMBOL SIMPAN
              // ==================================================

              SizedBox(
                width: double.infinity,
                height: 55,
                child:
                    ElevatedButton.icon(
                  onPressed:
                      _isSaving
                          ? null
                          : _saveChanges,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 21,
                          height: 21,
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
                              .save_outlined,
                        ),
                  label: Text(
                    _isSaving
                        ? 'Menyimpan...'
                        : 'Simpan Perubahan',
                    style:
                        const TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.blue,
                    foregroundColor:
                        Colors.white,
                    disabledBackgroundColor:
                        Colors.blue.shade300,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        15,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}