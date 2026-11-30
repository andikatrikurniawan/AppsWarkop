import 'dart:math';
import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../models/model_menu.dart';
import '../models/order_model.dart';
import '../services/firebase_service.dart';

class CartProvider with ChangeNotifier {
  final List<CartModel> _items = [];
  final List<OrderModel> _orderHistory = [];
  bool _isHistoryLoaded = false;

  List<CartModel> get items => List.unmodifiable(_items);
  List<OrderModel> get orderHistory => List.unmodifiable(_orderHistory);
  bool get isHistoryLoaded => _isHistoryLoaded;

  /// Load riwayat transaksi dari Cloud Firestore online
  Future<void> loadOrdersFromDatabase({String? userId}) async {
    try {
      final orders = await FirebaseService.instance.getUserTransactions(userId);
      _orderHistory.clear();
      _orderHistory.addAll(orders);
      _isHistoryLoaded = true;
      notifyListeners();
    } catch (_) {
      // In-memory fallback
    }
  }

  /// Tambah item ke keranjang dengan kustomisasi
  void addToCart(
    MenuModel menu, {
    int qty = 1,
    String variant = 'Dingin',
    String sugarLevel = 'Normal',
    String notes = '',
  }) {
    final key = '${menu.id}_${variant}_$sugarLevel';
    final index = _items.indexWhere((item) => item.itemKey == key);

    if (index != -1) {
      _items[index].qty += qty;
      if (notes.isNotEmpty) {
        _items[index].notes = notes;
      }
    } else {
      _items.add(
        CartModel(
          menu: menu,
          qty: qty,
          variant: variant,
          sugarLevel: sugarLevel,
          notes: notes,
        ),
      );
    }

    notifyListeners();
  }

  /// Tambah Qty
  void increaseQty(CartModel item) {
    item.qty++;
    notifyListeners();
  }

  /// Kurang Qty (jika 1 maka dihapus)
  void decreaseQty(CartModel item) {
    if (item.qty > 1) {
      item.qty--;
    } else {
      _items.remove(item);
    }
    notifyListeners();
  }

  /// Hapus satu item
  void removeItem(CartModel item) {
    _items.remove(item);
    notifyListeners();
  }

  /// Total Harga
  int get totalPrice {
    return _items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  /// Total Pcs
  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.qty);
  }

  /// Kosongkan Keranjang
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  /// Checkout dan buat pesanan baru lalu simpan ke database online Firebase Cloud Firestore
  Future<OrderModel> checkoutOrder({
    required OrderType orderType,
    required String tableNumber,
    required PaymentMethod paymentMethod,
    String? userId,
  }) async {
    final subtotal = totalPrice;
    const tax = 0; // Bebas pajak / sudah termasuk
    final total = subtotal + tax;

    // Generate Order ID random unik: misal WD-7492
    final randomDigits = 1000 + Random().nextInt(9000);
    final orderId = 'WD-$randomDigits';

    final newOrder = OrderModel(
      orderId: orderId,
      userId: userId,
      orderDate: DateTime.now(),
      items: List.from(_items),
      subtotal: subtotal,
      tax: tax,
      totalAmount: total,
      orderType: orderType,
      tableNumber: tableNumber.isEmpty ? 'Bungkus' : tableNumber,
      paymentMethod: paymentMethod,
    );

    // Simpan ke database online Firebase Firestore
    try {
      await FirebaseService.instance.saveTransaction(newOrder);
    } catch (_) {}

    _orderHistory.insert(0, newOrder);
    _items.clear();
    notifyListeners();

    return newOrder;
  }
}