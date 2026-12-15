import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class AttendanceService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  // Koordinat lokasi SMK Negeri 1 Talaud
  static const double sekolahLat = 4.0042;
  static const double sekolahLng = 126.6806;
  static const double maxRadiusMeter = 500.0; // Maksimal 500 meter dari sekolah

  /// Menghitung jarak antara dua koordinat lat/lng menggunakan rumus Haversine (dalam Meter)
  static double hitungJarakMeters({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const double r = 6371000; // Radius bumi dalam meter
    final double dLat = (lat2 - lat1) * (pi / 180.0);
    final double dLon = (lon2 - lon1) * (pi / 180.0);
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * (pi / 180.0)) *
            cos(lat2 * (pi / 180.0)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  /// Verifikasi apakah lokasi koordinat pengguna berada dalam radius area sekolah
  static bool periksaDalamRadius({
    required double userLat,
    required double userLng,
    double maxRadius = maxRadiusMeter,
  }) {
    final jarak = hitungJarakMeters(
      lat1: userLat,
      lon1: userLng,
      lat2: sekolahLat,
      lon2: sekolahLng,
    );
    return jarak <= maxRadius;
  }

  /// Ambil foto selfie dari kamera depan. Return null jika user batal.
  Future<XFile?> ambilSelfie() {
    return _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 50,
      maxWidth: 480,
      maxHeight: 480,
    );
  }

  /// Unggah foto ke Firebase Storage dan kembalikan URL download.
  Future<String?> unggahFotoToStorage(XFile foto) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User belum login, silakan login ulang.');
    }

    try {
      final bytes = await foto.readAsBytes();
      if (bytes.isEmpty) {
        throw Exception('File foto kosong, silakan ambil foto kembali.');
      }

      final namaFile = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('attendance/${user.uid}/$namaFile');

      final snapshot = await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      if (snapshot.state == TaskState.success) {
        return await snapshot.ref.getDownloadURL();
      }
      return null;
    } catch (e) {
      debugPrint('Warning: Firebase Storage upload error, falling back to base64: $e');
      return null; // Fallback jika Storage belum disetup rule-nya
    }
  }

  /// Simpan data absensi lengkap ke Cloud Firestore
  Future<void> simpanAbsensi({
    required String uid,
    required String tanggal,
    required String waktu,
    required String fotoBase64,
    String? fotoUrl,
    double? latitude,
    double? longitude,
  }) async {
    final Map<String, dynamic> data = {
      'uid': uid,
      'tanggal': tanggal,
      'waktu': waktu,
      'foto_base64': fotoBase64,
      'status': 'Menunggu Verifikasi',
      'timestamp': FieldValue.serverTimestamp(),
    };

    if (fotoUrl != null && fotoUrl.isNotEmpty) {
      data['foto_url'] = fotoUrl;
    }

    if (latitude != null && longitude != null) {
      data['latitude'] = latitude;
      data['longitude'] = longitude;
      data['jarak_ke_sekolah_m'] = hitungJarakMeters(
        lat1: latitude,
        lon1: longitude,
        lat2: sekolahLat,
        lon2: sekolahLng,
      ).round();
    }

    await _firestore.collection('absensi').add(data);
  }
}
