import 'package:cloud_firestore/cloud_firestore.dart';

class CarModel {
  final String id;
  final String userId;
  final String merk;
  final String model;
  final String tahun;
  final String harga;
  final String kilometer;
  final String transmisi;
  final String bahanBakar;
  final String kondisi;
  final String lokasi;
  final String deskripsi;
  final String imageUrl;
  final bool isAvailable;
  final DateTime? createdAt;

  CarModel({
    required this.id,
    required this.userId,
    required this.merk,
    required this.model,
    required this.tahun,
    required this.harga,
    required this.kilometer,
    required this.transmisi,
    required this.bahanBakar,
    required this.kondisi,
    required this.lokasi,
    required this.deskripsi,
    required this.imageUrl,
    required this.isAvailable,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'merk': merk,
      'model': model,
      'tahun': tahun,
      'harga': harga,
      'kilometer': kilometer,
      'transmisi': transmisi,
      'bahanBakar': bahanBakar,
      'kondisi': kondisi,
      'lokasi': lokasi,
      'deskripsi': deskripsi,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory CarModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    DateTime? date;

    final createdAt = map['createdAt'];

    if (createdAt is Timestamp) {
      date = createdAt.toDate();
    }

    return CarModel(
      id: id,
      userId: (map['userId'] ?? '').toString(),
      merk: (map['merk'] ?? '').toString(),
      model: (map['model'] ?? '').toString(),
      tahun: (map['tahun'] ?? '').toString(),
      harga: (map['harga'] ?? '').toString(),
      kilometer: (map['kilometer'] ?? '').toString(),
      transmisi: (map['transmisi'] ?? '').toString(),
      bahanBakar: (map['bahanBakar'] ?? '').toString(),
      kondisi: (map['kondisi'] ?? 'Bekas').toString(),
      lokasi: (map['lokasi'] ?? '').toString(),
      deskripsi: (map['deskripsi'] ?? '').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      isAvailable: map['isAvailable'] == true,
      createdAt: date,
    );
  }
}
