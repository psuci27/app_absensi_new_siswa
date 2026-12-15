import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Inisialisasi Firebase Cloud Messaging (FCM) & minta izin notifikasi
  static Future<void> initialize() async {
    try {
      // 1. Minta izin notifikasi (untuk iOS / Web / Android 13+)
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('FCM: Izin notifikasi diberikan oleh pengguna.');
      } else {
        debugPrint('FCM: Izin notifikasi ditolak atau belum diberikan.');
      }

      // 2. Ambil token FCM perangkat ini dan simpan ke Firestore
      String? token = await _messaging.getToken();
      if (token != null) {
        await _simpanTokenFCM(token);
      }

      // 3. Listener token jika diperbarui
      _messaging.onTokenRefresh.listen(_simpanTokenFCM);

      // 4. Tangani pesan saat aplikasi berjalan di foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM Foreground Message: ${message.notification?.title} - ${message.notification?.body}');
      });
    } catch (e) {
      debugPrint('FCM Initialization error: $e');
    }
  }

  /// Simpan FCM Token ke dokumen user yang sedang login di Firestore
  static Future<void> _simpanTokenFCM(String token) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'fcm_token': token,
          'last_token_update': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        debugPrint('FCM Token berhasil disimpan ke Firestore.');
      }
    } catch (e) {
      debugPrint('Gagal menyimpan FCM token: $e');
    }
  }

  /// Buat pengingat otomatis di latar belakang (disimpan ke Firestore 'notifikasi')
  static Future<void> kirimNotifikasiPengingat({
    required String uid,
    required String judul,
    required String pesan,
    String jenis = 'pengingat',
  }) async {
    try {
      await _firestore.collection('notifikasi').add({
        'uid': uid,
        'judul': judul,
        'pesan': pesan,
        'jenis': jenis,
        'status': 'Menunggu',
        'timestamp': FieldValue.serverTimestamp(),
      });
      debugPrint('Notifikasi pengingat berhasil dikirim ke Firestore.');
    } catch (e) {
      debugPrint('Gagal mengirim notifikasi pengingat: $e');
    }
  }
}
