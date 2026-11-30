import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../services/firebase_service.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  final FirebaseService _fbService = FirebaseService.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isEmailVerified => _currentUser?.isEmailVerified ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Inisialisasi status login (cek Firebase Auth & local session)
  Future<void> initAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_fbService.isFirebaseAvailable) {
        final fbUser = FirebaseAuth.instance.currentUser;
        if (fbUser != null) {
          await fbUser.reload();
          final userProfile = await _fbService.getUserProfile(fbUser.uid);
          if (userProfile != null) {
            _currentUser = userProfile.copyWith(
              isEmailVerified: fbUser.emailVerified,
            );
            _isLoading = false;
            notifyListeners();
            return;
          }
        }
      }

      // Fallback ke local active session
      _currentUser = await _db.getActiveSessionUser();
    } catch (_) {
      _currentUser = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Login Pengguna (Firebase Auth & fallback Database)
  Future<bool> login(String identifier, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final cleanId = identifier.trim();

    // 1. Coba login via Firebase Auth jika identifier adalah email dan Firebase aktif
    if (_fbService.isFirebaseAvailable && cleanId.contains('@')) {
      try {
        final cred = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: cleanId,
              password: password,
            )
            .timeout(const Duration(seconds: 8));

        if (cred.user != null) {
          try {
            await cred.user!.reload().timeout(const Duration(seconds: 4));
          } catch (_) {}

          UserModel? profile;
          try {
            profile = await _fbService
                .getUserProfile(cred.user!.uid)
                .timeout(const Duration(seconds: 4));
          } catch (_) {}

          if (profile == null) {
            // Jika dokumen profil belum ada di Firestore, buatkan dokumen default
            profile = UserModel(
              id: cred.user!.uid,
              name: cred.user!.displayName ?? cleanId.split('@').first,
              email: cleanId,
              phone: cred.user!.phoneNumber ?? '',
              password: '',
              photoUrl: cred.user!.photoURL,
              balance: 25000,
              points: 100,
              memberTier: 'Silver',
              isEmailVerified: cred.user!.emailVerified,
              createdAt: DateTime.now(),
            );
            try {
              await _fbService
                  .saveUserProfile(profile)
                  .timeout(const Duration(seconds: 4));
            } catch (_) {}
          } else {
            profile = profile.copyWith(
              isEmailVerified: cred.user!.emailVerified,
              photoUrl: profile.photoUrl ?? cred.user!.photoURL,
            );
            if (cred.user!.emailVerified && !profile.isEmailVerified) {
              await _fbService.updateEmailVerification(cred.user!.uid, true);
            }
          }

          _currentUser = profile;
          await _db.setActiveSession(profile.id);
          _isLoading = false;
          notifyListeners();
          return true;
        }
      } on FirebaseAuthException catch (e) {
        debugPrint("FirebaseAuth login error: ${e.code}");
        if (e.code == 'user-not-found' ||
            e.code == 'wrong-password' ||
            e.code == 'invalid-credential') {
          _errorMessage = "Email atau kata sandi tidak cocok.";
          _isLoading = false;
          notifyListeners();
          return false;
        } else if (e.code == 'invalid-email') {
          _errorMessage = "Format alamat email tidak valid.";
          _isLoading = false;
          notifyListeners();
          return false;
        } else if (e.code == 'too-many-requests') {
          _errorMessage =
              "Terlalu banyak percobaan masuk. Silakan tunggu beberapa saat.";
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } catch (e) {
        debugPrint("Firebase login generic error: $e");
      }
    }

    // 2. Fallback ke database lokal (termasuk untuk akun demo Andika)
    try {
      final user = await _db.authenticate(cleanId, password);
      if (user != null) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage ??= "Email/No. HP atau kata sandi tidak sesuai.";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = "Terjadi kesalahan saat masuk. Silakan coba lagi.";
      _isLoading = false;
      notifyListeners();
      return false;
    } finally {
      if (_isLoading) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Registrasi Akun Asli dengan Verifikasi Email (Firebase Auth + Cloud Firestore)
  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final cleanEmail = email.trim().toLowerCase();
    final cleanName = name.trim();
    final cleanPhone = phone.trim();

    // 1. Registrasi via Firebase Auth
    if (_fbService.isFirebaseAvailable) {
      try {
        final cred = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: cleanEmail,
              password: password,
            )
            .timeout(const Duration(seconds: 8));

        if (cred.user != null) {
          // Update display name
          try {
            await cred.user!
                .updateDisplayName(cleanName)
                .timeout(const Duration(seconds: 4));
          } catch (_) {}

          // 🔥 KIRIM EMAIL VERIFIKASI KE EMAIL ASLI
          try {
            await cred.user!
                .sendEmailVerification()
                .timeout(const Duration(seconds: 5));
            debugPrint("📧 Email verifikasi Firebase telah dikirim ke $cleanEmail");
          } catch (e) {
            debugPrint("Gagal kirim verifikasi email: $e");
          }

          final newUser = UserModel(
            id: cred.user!.uid,
            name: cleanName,
            email: cleanEmail,
            phone: cleanPhone,
            password: '',
            photoUrl: cred.user!.photoURL,
            balance: 25000, // Bonus pembuka member baru
            points: 100, // Bonus poin pembuka
            memberTier: 'Silver',
            isEmailVerified: false,
            createdAt: DateTime.now(),
          );

          // Simpan ke Cloud Firestore & Local DB
          try {
            await _fbService
                .saveUserProfile(newUser)
                .timeout(const Duration(seconds: 4));
          } catch (e) {
            debugPrint("saveUserProfile Firestore timeout/error: $e");
          }

          await _db.setActiveSession(newUser.id);

          _currentUser = newUser;
          _isLoading = false;
          notifyListeners();
          return true;
        }
      } on FirebaseAuthException catch (e) {
        debugPrint("FirebaseAuth register error: ${e.code}");
        if (e.code == 'email-already-in-use') {
          _errorMessage =
              "Email sudah terdaftar & aktif! Silakan kembali dan klik MASUK.";
        } else if (e.code == 'weak-password') {
          _errorMessage =
              "Kata sandi terlalu lemah. Gunakan minimal 6 karakter kombinasi.";
        } else if (e.code == 'invalid-email') {
          _errorMessage = "Format alamat email tidak valid.";
        } else {
          _errorMessage = e.message ?? "Pendaftaran gagal. Silakan coba lagi.";
        }
        _isLoading = false;
        notifyListeners();
        return false;
      } catch (e) {
        debugPrint("Firebase registration fallback error: $e");
        if (e.toString().contains('email-already-in-use') ||
            e.toString().contains('already exists') ||
            e.toString().contains('EMAIL_EXISTS')) {
          _errorMessage =
              "Email sudah terdaftar & aktif! Silakan kembali dan klik MASUK.";
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }
    }

    // 2. Fallback ke database lokal jika Firebase belum terhubung ke internet/console
    try {
      final newUser = UserModel(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        name: cleanName,
        email: cleanEmail,
        phone: cleanPhone,
        password: password,
        balance: 25000,
        points: 100,
        memberTier: 'Silver',
        isEmailVerified: false,
        createdAt: DateTime.now(),
      );

      final success = await _db.registerUser(newUser);
      if (success) {
        _currentUser = newUser;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            "Email sudah terdaftar & aktif! Silakan kembali dan klik MASUK.";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = "Pendaftaran gagal. Silakan coba lagi.";
      _isLoading = false;
      notifyListeners();
      return false;
    } finally {
      if (_isLoading) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Cek apakah pengguna sudah klik link di email verifikasi
  Future<bool> checkEmailVerified() async {
    if (_fbService.isFirebaseAvailable) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await user.reload();
          final isVerified = FirebaseAuth.instance.currentUser?.emailVerified ?? false;

          if (isVerified) {
            await _fbService.updateEmailVerification(user.uid, true);
            _currentUser = _currentUser?.copyWith(isEmailVerified: true);
            notifyListeners();
            return true;
          }
        }
      } catch (e) {
        debugPrint("Gagal memeriksa verifikasi email: $e");
      }
    } else {
      // Pada mode demo/local fallback
      if (_currentUser != null) {
        final updated = _currentUser!.copyWith(isEmailVerified: true);
        _currentUser = updated;
        await _db.updateUser(updated);
        notifyListeners();
        return true;
      }
    }
    return _currentUser?.isEmailVerified ?? false;
  }

  /// Kirim ulang email verifikasi
  Future<bool> resendVerificationEmail() async {
    if (_fbService.isFirebaseAvailable) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await user.sendEmailVerification();
          debugPrint("📧 Email verifikasi Firebase dikirim ulang ke ${user.email}");
          return true;
        }
      } on FirebaseAuthException catch (e) {
        if (e.code == 'too-many-requests') {
          _errorMessage = "Terlalu sering mengirim. Silakan tunggu 1 menit.";
        } else {
          _errorMessage = e.message;
        }
        notifyListeners();
        return false;
      } catch (e) {
        _errorMessage = "Gagal mengirim email: $e";
        notifyListeners();
        return false;
      }
    }
    return true;
  }

  /// Logout
  Future<void> logout() async {
    if (_fbService.isFirebaseAvailable) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    _currentUser = null;
    await _db.clearSession();
    notifyListeners();
  }

  /// Top Up Saldo Pengguna (Sync Firestore & Local)
  Future<void> topUpBalance(int amount) async {
    if (_currentUser == null) return;

    final updated = _currentUser!.copyWith(
      balance: _currentUser!.balance + amount,
    );
    _currentUser = updated;
    await _db.updateUser(updated);
    await _fbService.updateUserBalance(updated.id, updated.balance);
    notifyListeners();
  }

  /// Kurangi Saldo saat bayar dengan WarkopPay (Sync Firestore & Local)
  Future<void> deductBalance(int amount) async {
    if (_currentUser == null) return;

    final newBalance = (_currentUser!.balance - amount).clamp(0, 999999999);
    final updated = _currentUser!.copyWith(balance: newBalance);
    _currentUser = updated;
    await _db.updateUser(updated);
    await _fbService.updateUserBalance(updated.id, updated.balance);
    notifyListeners();
  }

  /// Tambah Poin Reward (Sync Firestore & Local)
  Future<void> addPoints(int earnedPoints) async {
    if (_currentUser == null) return;

    final updated = _currentUser!.copyWith(
      points: _currentUser!.points + earnedPoints,
    );
    _currentUser = updated;
    await _db.updateUser(updated);
    await _fbService.updateUserPoints(updated.id, updated.points);
    notifyListeners();
  }

  /// Perbarui Foto Profil / Avatar User (Sync Firestore & Local)
  Future<bool> updateProfilePhoto(String newPhotoUrl) async {
    if (_currentUser == null) return false;

    final updated = _currentUser!.copyWith(photoUrl: newPhotoUrl);
    _currentUser = updated;
    notifyListeners();

    await _db.updateUser(updated);
    if (_fbService.isFirebaseAvailable) {
      await _fbService.updateUserAvatar(updated.id, newPhotoUrl);
    }
    return true;
  }
}
