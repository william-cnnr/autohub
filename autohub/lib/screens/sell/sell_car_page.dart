import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/car_service.dart';

class SellCarPage extends StatefulWidget {
  const SellCarPage({super.key});

  @override
  State<SellCarPage> createState() => _SellCarPageState();
}

class _SellCarPageState extends State<SellCarPage> {
  final CarService _carService = CarService();

  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final ImagePicker _picker = ImagePicker();

  // ============================================================
  // CONTROLLER
  // ============================================================

  final TextEditingController _merkController =
      TextEditingController();

  final TextEditingController _modelController =
      TextEditingController();

  final TextEditingController _tahunController =
      TextEditingController();

  final TextEditingController _hargaController =
      TextEditingController();

  final TextEditingController _kilometerController =
      TextEditingController();

  final TextEditingController _lokasiController =
      TextEditingController();

  final TextEditingController _deskripsiController =
      TextEditingController();

  // ============================================================
  // VARIABLE
  // ============================================================

  String _kategori = 'SUV';
  String _transmisi = 'Manual';
  String _bahanBakar = 'Bensin';
  String _kondisi = 'Bekas';

  File? _selectedImage;

  bool _isSaving = false;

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
  // PILIH GAMBAR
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
        _selectedImage =
            File(pickedFile.path);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memilih gambar: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // HAPUS GAMBAR
  // ============================================================

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  // ============================================================
  // SIMPAN MOBIL
  // ============================================================

  Future<void> _saveCar() async {
    // ==========================================================
    // VALIDASI FORM
    // ==========================================================

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // ==========================================================
    // WAJIB ADA GAMBAR
    // ==========================================================

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan pilih gambar kendaraan terlebih dahulu.',
          ),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      // ========================================================
      // SIMPAN DATA MOBIL
      // ========================================================

      await _carService.addCar(
        merk: _merkController.text.trim(),
        model: _modelController.text.trim(),
        tahun: _tahunController.text.trim(),
        harga: _hargaController.text.trim(),
        kilometer: _kilometerController.text.trim(),

        // KATEGORI BARU
        kategori: _kategori,

        transmisi: _transmisi,
        bahanBakar: _bahanBakar,
        kondisi: _kondisi,
        lokasi: _lokasiController.text.trim(),
        deskripsi: _deskripsiController.text.trim(),
        imageFile: _selectedImage,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Mobil berhasil dipublikasikan.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menambahkan mobil:\n$e',
          ),
          backgroundColor: Colors.red,
          duration:
              const Duration(seconds: 5),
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
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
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
      padding:
          const EdgeInsets.only(bottom: 16),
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
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ============================================================
  // VALIDASI
  // ============================================================

  String? _requiredValidator(
    String? value,
    String field,
  ) {
    if (value == null ||
        value.trim().isEmpty) {
      return '$field wajib diisi';
    }

    return null;
  }

  // ============================================================
  // IMAGE PICKER UI
  // ============================================================

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto Kendaraan',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'Tambahkan foto kendaraan agar calon pembeli dapat melihat kondisi mobil.',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 16),

        if (_selectedImage == null)
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius:
                    BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Container(
                    width: 65,
                    height: 65,
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.blue.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons
                          .add_a_photo_outlined,
                      color: Colors.blue,
                      size: 32,
                    ),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'Tambah Foto Mobil',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Tekan untuk memilih dari galeri',
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(18),
                child: Image.file(
                  _selectedImage!,
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),

              Positioned(
                top: 12,
                right: 12,
                child: Row(
                  children: [
                    Material(
                      color: Colors.white,
                      shape:
                          const CircleBorder(),
                      elevation: 3,
                      child: IconButton(
                        tooltip:
                            'Ganti foto',
                        onPressed: _pickImage,
                        icon: const Icon(
                          Icons.edit,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Material(
                      color: Colors.white,
                      shape:
                          const CircleBorder(),
                      elevation: 3,
                      child: IconButton(
                        tooltip:
                            'Hapus foto',
                        onPressed:
                            _removeImage,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

        const SizedBox(height: 8),

        Text(
          'Gunakan foto kendaraan yang jelas dan tidak buram.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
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

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        title: const Text(
          'Jual Mobil',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ========================================================
      // FORM
      // ========================================================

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
              // HEADER
              // ==================================================

              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.all(20),
                decoration:
                    BoxDecoration(
                  color:
                      Colors.blue.shade50,
                  borderRadius:
                      BorderRadius.circular(18),
                  border: Border.all(
                    color:
                        Colors.blue.shade100,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      decoration:
                          BoxDecoration(
                        color: Colors.blue,
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),
                      ),
                      child: const Icon(
                        Icons.directions_car,
                        color: Colors.white,
                        size: 30,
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
                          const Text(
                            'Jual Mobil Kamu',
                            style:
                                TextStyle(
                              fontSize: 19,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 5,
                          ),

                          Text(
                            'Lengkapi informasi mobil agar mudah ditemukan pembeli.',
                            style:
                                TextStyle(
                              fontSize: 12,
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
                height: 28,
              ),

              // ==================================================
              // FOTO
              // ==================================================

              _buildImagePicker(),

              const SizedBox(
                height: 30,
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

              const SizedBox(height: 6),

              Text(
                'Masukkan informasi dasar kendaraan.',
                style: TextStyle(
                  fontSize: 13,
                  color:
                      Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 16),

              // ==================================================
              // MEREK
              // ==================================================

              _buildTextField(
                controller:
                    _merkController,
                label: 'Merek Mobil',
                hint:
                    'Contoh: Toyota',
                icon:
                    Icons
                        .directions_car_outlined,
                validator: (value) {
                  return _requiredValidator(
                    value,
                    'Merek mobil',
                  );
                },
              ),

              // ==================================================
              // MODEL
              // ==================================================

              _buildTextField(
                controller:
                    _modelController,
                label: 'Model Mobil',
                hint:
                    'Contoh: Avanza',
                icon:
                    Icons.car_rental,
                validator: (value) {
                  return _requiredValidator(
                    value,
                    'Model mobil',
                  );
                },
              ),

              // ==================================================
              // TAHUN
              // ==================================================

              _buildTextField(
                controller:
                    _tahunController,
                label: 'Tahun',
                hint:
                    'Contoh: 2022',
                icon:
                    Icons
                        .calendar_today_outlined,
                keyboardType:
                    TextInputType.number,
                validator: (value) {
                  return _requiredValidator(
                    value,
                    'Tahun',
                  );
                },
              ),

              // ==================================================
              // HARGA
              // ==================================================

              _buildTextField(
                controller:
                    _hargaController,
                label: 'Harga',
                hint:
                    'Contoh: 185000000',
                icon:
                    Icons
                        .payments_outlined,
                keyboardType:
                    TextInputType.number,
                validator: (value) {
                  return _requiredValidator(
                    value,
                    'Harga',
                  );
                },
              ),

              // ==================================================
              // KILOMETER
              // ==================================================

              _buildTextField(
                controller:
                    _kilometerController,
                label: 'Kilometer',
                hint:
                    'Contoh: 45000',
                icon: Icons.speed,
                keyboardType:
                    TextInputType.number,
                validator: (value) {
                  return _requiredValidator(
                    value,
                    'Kilometer',
                  );
                },
              ),

              // ==================================================
              // KATEGORI MOBIL
              // ==================================================

              _buildDropdown(
                label: 'Kategori Mobil',
                icon:
                    Icons.category_outlined,
                value: _kategori,
                items: const [
                  'Sedan',
                  'SUV',
                  'MPV',
                  'Hatchback',
                  'Pickup',
                  'Coupe',
                  'Convertible',
                  'Electric',
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _kategori = value;
                  });
                },
              ),

              const SizedBox(height: 10),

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

              const SizedBox(height: 6),

              Text(
                'Pilih spesifikasi kendaraan.',
                style: TextStyle(
                  fontSize: 13,
                  color:
                      Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 16),

              // ==================================================
              // TRANSMISI
              // ==================================================

              _buildDropdown(
                label: 'Transmisi',
                icon:
                    Icons.settings_outlined,
                value: _transmisi,
                items: const [
                  'Manual',
                  'Automatic',
                  'CVT',
                  'DCT',
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _transmisi = value;
                  });
                },
              ),

              // ==================================================
              // BAHAN BAKAR
              // ==================================================

              _buildDropdown(
                label: 'Bahan Bakar',
                icon: Icons
                    .local_gas_station_outlined,
                value: _bahanBakar,
                items: const [
                  'Bensin',
                  'Diesel',
                  'Hybrid',
                  'Listrik',
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _bahanBakar = value;
                  });
                },
              ),

              // ==================================================
              // KONDISI
              // ==================================================

              _buildDropdown(
                label: 'Kondisi',
                icon:
                    Icons.verified_outlined,
                value: _kondisi,
                items: const [
                  'Baru',
                  'Bekas',
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _kondisi = value;
                  });
                },
              ),

              const SizedBox(height: 10),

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

              const SizedBox(height: 6),

              Text(
                'Beritahu calon pembeli lokasi mobil berada.',
                style: TextStyle(
                  fontSize: 13,
                  color:
                      Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller:
                    _lokasiController,
                label: 'Lokasi',
                hint:
                    'Contoh: Balige, Sumatera Utara',
                icon: Icons
                    .location_on_outlined,
                validator: (value) {
                  return _requiredValidator(
                    value,
                    'Lokasi',
                  );
                },
              ),

              const SizedBox(height: 10),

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

              const SizedBox(height: 6),

              Text(
                'Tambahkan informasi tambahan mengenai mobil.',
                style: TextStyle(
                  fontSize: 13,
                  color:
                      Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller:
                    _deskripsiController,
                label: 'Deskripsi',
                hint:
                    'Contoh: Kondisi sangat baik, mesin terawat...',
                icon:
                    Icons.description_outlined,
                maxLines: 5,
                validator: (value) {
                  return _requiredValidator(
                    value,
                    'Deskripsi',
                  );
                },
              ),

              const SizedBox(height: 12),

              // ==================================================
              // INFO
              // ==================================================

              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.all(15),
                decoration:
                    BoxDecoration(
                  color:
                      Colors.orange.shade50,
                  borderRadius:
                      BorderRadius.circular(14),
                  border: Border.all(
                    color:
                        Colors.orange.shade100,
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
                          .orange.shade800,
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child: Text(
                        'Pastikan foto dan semua informasi mobil sudah benar sebelum dipublikasikan.',
                        style:
                            TextStyle(
                          fontSize: 13,
                          color: Colors
                              .orange
                              .shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ==================================================
              // BUTTON PUBLIKASI
              // ==================================================

              SizedBox(
                width: double.infinity,
                height: 55,
                child:
                    ElevatedButton.icon(
                  onPressed: _isSaving
                      ? null
                      : _saveCar,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 21,
                          height: 21,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color:
                                Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons
                              .publish_outlined,
                        ),
                  label: Text(
                    _isSaving
                        ? 'Mengupload...'
                        : 'Publikasikan Mobil',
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

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}