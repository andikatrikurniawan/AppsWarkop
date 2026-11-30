import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class FirebaseService {
  static final FirebaseService instance = FirebaseService._internal();

  FirebaseService._internal();

  bool _isFirebaseAvailable = false;
  FirebaseFirestore? _firestore;

  bool get isFirebaseAvailable => _isFirebaseAvailable;

  /// Inisialisasi Firebase & Cloud Firestore
  Future<void> init() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _firestore = FirebaseFirestore.instance;
      // Konfigurasi offline persistence Firestore (hanya untuk mobile/desktop native, bukan web agar tidak terkunci di browser)
      if (!kIsWeb) {
        _firestore!.settings = const Settings(
          persistenceEnabled: true,
          cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
        );
      }
      _isFirebaseAvailable = true;
      debugPrint("✅ Firebase & Cloud Firestore berhasil terhubung!");
    } catch (e) {
      _isFirebaseAvailable = false;
      debugPrint("⚠️ Firebase belum terhubung ke console aktif, beralih ke local storage fallback: $e");
    }
  }

  // ==========================================
  // USERS COLLECTION (Cloud Firestore)
  // ==========================================

  /// Simpan / perbarui dokumen user di Firestore
  Future<void> saveUserProfile(UserModel user) async {
    // Selalu simpan ke local database sebagai backup
    await DatabaseService.instance.updateUser(user);

    if (_isFirebaseAvailable && _firestore != null) {
      try {
        await _firestore!
            .collection('users')
            .doc(user.id)
            .set(user.toJson(), SetOptions(merge: true))
            .timeout(const Duration(seconds: 4));
        debugPrint("☁️ Profil user tersimpan di Cloud Firestore: ${user.email}");
      } catch (e) {
        debugPrint("Gagal simpan ke Firestore: $e");
      }
    }
  }

  /// Ambil profil user dari Firestore
  Future<UserModel?> getUserProfile(String uid) async {
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        final doc = await _firestore!
            .collection('users')
            .doc(uid)
            .get()
            .timeout(const Duration(seconds: 4));
        if (doc.exists && doc.data() != null) {
          return UserModel.fromJson(doc.data()!);
        }
      } catch (e) {
        debugPrint("Gagal mengambil profil dari Firestore: $e");
      }
    }
    // Fallback ke local database
    return await DatabaseService.instance.getUserById(uid);
  }

  /// Perbarui status verifikasi email di Firestore
  Future<void> updateEmailVerification(String uid, bool isVerified) async {
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        await _firestore!
            .collection('users')
            .doc(uid)
            .update({
              'isEmailVerified': isVerified,
            })
            .timeout(const Duration(seconds: 4));
      } catch (_) {}
    }
  }

  /// Perbarui saldo di Firestore
  Future<void> updateUserBalance(String uid, int balance) async {
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        await _firestore!
            .collection('users')
            .doc(uid)
            .update({
              'balance': balance,
            })
            .timeout(const Duration(seconds: 4));
      } catch (_) {}
    }
  }

  /// Perbarui poin di Firestore
  Future<void> updateUserPoints(String uid, int points) async {
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        await _firestore!
            .collection('users')
            .doc(uid)
            .update({
              'points': points,
            })
            .timeout(const Duration(seconds: 4));
      } catch (_) {}
    }
  }

  /// Perbarui URL Foto Profil / Avatar di Firestore
  Future<void> updateUserAvatar(String uid, String photoUrl) async {
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        await _firestore!
            .collection('users')
            .doc(uid)
            .update({
              'photoUrl': photoUrl,
            })
            .timeout(const Duration(seconds: 4));
      } catch (_) {}
    }
  }

  // ==========================================
  // TRANSACTIONS COLLECTION (Cloud Firestore)
  // ==========================================

  /// Simpan transaksi baru ke Cloud Firestore
  Future<void> saveTransaction(OrderModel order) async {
    // Simpan ke local db terlebih dahulu
    await DatabaseService.instance.saveTransaction(order);

    if (_isFirebaseAvailable && _firestore != null) {
      try {
        final Map<String, dynamic> data = order.toJson();
        data['serverTimestamp'] = FieldValue.serverTimestamp();

        await _firestore!
            .collection('transactions')
            .doc(order.orderId)
            .set(data);
        debugPrint("☁️ Transaksi ${order.orderId} berhasil tersimpan di Cloud Firestore!");
      } catch (e) {
        debugPrint("Gagal simpan transaksi ke Firestore: $e");
      }
    }
  }

  /// Ambil riwayat transaksi pengguna dari Cloud Firestore
  Future<List<OrderModel>> getUserTransactions(String? userId) async {
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        Query query = _firestore!.collection('transactions');
        if (userId != null && userId.isNotEmpty) {
          query = query.where('userId', isEqualTo: userId);
        }

        final snapshot = await query.get();
        if (snapshot.docs.isNotEmpty) {
          final list = snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return OrderModel.fromJson(data);
          }).toList();

          // Urutkan transaksi terbaru di atas
          list.sort((a, b) => b.orderDate.compareTo(a.orderDate));
          return list;
        }
      } catch (e) {
        debugPrint("Gagal mengambil transaksi dari Firestore: $e");
      }
    }

    // Fallback ke local database
    if (userId != null && userId.isNotEmpty) {
      return await DatabaseService.instance.getTransactionsByUser(userId);
    }
    return await DatabaseService.instance.getAllTransactions();
  }

  /// Stream realtime untuk transaksi pengguna
  Stream<List<OrderModel>> streamUserTransactions(String? userId) {
    if (_isFirebaseAvailable && _firestore != null) {
      Query query = _firestore!.collection('transactions');
      if (userId != null && userId.isNotEmpty) {
        query = query.where('userId', isEqualTo: userId);
      }

      return query.snapshots().map((snapshot) {
        final list = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return OrderModel.fromJson(data);
        }).toList();
        list.sort((a, b) => b.orderDate.compareTo(a.orderDate));
        return list;
      });
    }

    // Fallback stream dari local memory
    return Stream.fromFuture(getUserTransactions(userId));
  }
}
