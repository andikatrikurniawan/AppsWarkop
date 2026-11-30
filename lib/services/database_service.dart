import 'dart:convert';
import 'dart:io';
import '../models/order_model.dart';
import '../models/user_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();

  DatabaseService._internal();

  bool _isInitialized = false;
  File? _dbFile;

  final List<UserModel> _users = [];
  final List<OrderModel> _transactions = [];
  String? _activeSessionUserId;

  List<UserModel> get users => List.unmodifiable(_users);
  List<OrderModel> get transactions => List.unmodifiable(_transactions);
  String? get activeSessionUserId => _activeSessionUserId;

  /// Inisialisasi Database
  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _dbFile = await _resolveDatabaseFile();

      if (await _dbFile!.exists()) {
        final content = await _dbFile!.readAsString();
        if (content.trim().isNotEmpty) {
          final Map<String, dynamic> data = jsonDecode(content);
          _loadFromMap(data);
          _isInitialized = true;
          return;
        }
      }

      // Inisialisasi data awal (Seed initial demo data)
      _seedDefaultData();
      await _flushToFile();
      _isInitialized = true;
    } catch (e) {
      // Fallback in-memory jika file system dibatasi
      _seedDefaultData();
      _isInitialized = true;
    }
  }

  Future<File> _resolveDatabaseFile() async {
    Directory dir;
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'] ??
          Platform.environment['USERPROFILE'] ??
          '.';
      dir = Directory('$appData/AppsWarkop');
    } else if (Platform.isMacOS || Platform.isLinux) {
      final home = Platform.environment['HOME'] ?? '.';
      dir = Directory('$home/.apps_warkop');
    } else {
      dir = Directory.systemTemp;
    }

    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}/warkop_database.json');
  }

  void _loadFromMap(Map<String, dynamic> map) {
    _users.clear();
    _transactions.clear();

    if (map['users'] != null) {
      for (final item in map['users'] as List<dynamic>) {
        _users.add(UserModel.fromJson(item as Map<String, dynamic>));
      }
    }

    if (map['transactions'] != null) {
      for (final item in map['transactions'] as List<dynamic>) {
        _transactions.add(OrderModel.fromJson(item as Map<String, dynamic>));
      }
    }

    _activeSessionUserId = map['activeSessionUserId'] as String?;

    // Pastikan akun demo selalu ada jika tabel kosong
    if (_users.isEmpty) {
      _seedDefaultData();
    }
  }

  void _seedDefaultData() {
    final demoUser = UserModel(
      id: 'usr_andika',
      name: 'Andika Tri Kurniawan',
      email: 'andika@warkop.id',
      phone: '+62 812-3456-7890',
      password: '123456',
      balance: 85000,
      points: 1250,
      memberTier: 'Gold',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    );

    _users.add(demoUser);
    _activeSessionUserId = demoUser.id;
  }

  Future<void> _flushToFile() async {
    if (_dbFile == null) return;
    try {
      final Map<String, dynamic> data = {
        'version': 1,
        'updatedAt': DateTime.now().toIso8601String(),
        'activeSessionUserId': _activeSessionUserId,
        'users': _users.map((u) => u.toJson()).toList(),
        'transactions': _transactions.map((t) => t.toJson()).toList(),
      };
      await _dbFile!.writeAsString(jsonEncode(data), flush: true);
    } catch (_) {
      // In-memory fallback
    }
  }

  // ==========================================
  // TRANSACTION OPERATIONS
  // ==========================================

  Future<List<OrderModel>> getAllTransactions() async {
    await init();
    return List.unmodifiable(_transactions);
  }

  Future<List<OrderModel>> getTransactionsByUser(String userId) async {
    await init();
    return _transactions.where((t) => t.userId == userId).toList();
  }

  Future<void> saveTransaction(OrderModel order) async {
    await init();
    _transactions.insert(0, order);
    await _flushToFile();
  }

  // ==========================================
  // USER & AUTH OPERATIONS
  // ==========================================

  Future<UserModel?> getUserById(String id) async {
    await init();
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<UserModel?> getUserByEmailOrPhone(String identifier) async {
    await init();
    final clean = identifier.trim().toLowerCase();
    try {
      return _users.firstWhere((u) =>
          u.email.toLowerCase() == clean || u.phone.replaceAll(' ', '') == clean);
    } catch (_) {
      return null;
    }
  }

  Future<UserModel?> authenticate(String identifier, String password) async {
    await init();
    final user = await getUserByEmailOrPhone(identifier);
    if (user != null && user.password == password) {
      await setActiveSession(user.id);
      return user;
    }
    return null;
  }

  Future<bool> registerUser(UserModel user) async {
    await init();
    final existing = await getUserByEmailOrPhone(user.email);
    if (existing != null) {
      return false; // Email sudah digunakan
    }
    _users.add(user);
    await setActiveSession(user.id);
    await _flushToFile();
    return true;
  }

  Future<void> updateUser(UserModel user) async {
    await init();
    final index = _users.indexWhere(
        (u) => u.id == user.id || u.email.toLowerCase() == user.email.toLowerCase());
    if (index != -1) {
      _users[index] = user;
    } else {
      _users.add(user);
    }
    await _flushToFile();
  }

  Future<void> setActiveSession(String? userId) async {
    await init();
    _activeSessionUserId = userId;
    await _flushToFile();
  }

  Future<UserModel?> getActiveSessionUser() async {
    await init();
    if (_activeSessionUserId == null) return null;
    return getUserById(_activeSessionUserId!);
  }

  Future<void> clearSession() async {
    await setActiveSession(null);
  }
}
