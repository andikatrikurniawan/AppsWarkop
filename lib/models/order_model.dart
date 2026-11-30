import 'cart_model.dart';

enum OrderType {
  dineIn,
  takeaway,
}

enum PaymentMethod {
  qris,
  cash,
  warkopPay,
}

class OrderModel {
  final String orderId;
  final String? userId;
  final DateTime orderDate;
  final List<CartModel> items;
  final int subtotal;
  final int tax;
  final int totalAmount;
  final OrderType orderType;
  final String tableNumber;
  final PaymentMethod paymentMethod;
  final String status;

  OrderModel({
    required this.orderId,
    this.userId,
    required this.orderDate,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.totalAmount,
    required this.orderType,
    required this.tableNumber,
    required this.paymentMethod,
    this.status = 'Diproses',
  });

  String get orderTypeLabel =>
      orderType == OrderType.dineIn ? 'Makan di Tempat' : 'Bawa Pulang (Takeaway)';

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case PaymentMethod.qris:
        return 'QRIS (Gopay / OVO / BCA / Dana)';
      case PaymentMethod.cash:
        return 'Tunai di Kasir';
      case PaymentMethod.warkopPay:
        return 'WarkopPay (Saldo Member)';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'userId': userId,
      'orderDate': orderDate.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'totalAmount': totalAmount,
      'orderType': orderType.name,
      'tableNumber': tableNumber,
      'paymentMethod': paymentMethod.name,
      'status': status,
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>?)
            ?.map((e) => CartModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    final orderTypeStr = json['orderType'] as String? ?? 'dineIn';
    final orderType = orderTypeStr == 'takeaway' ? OrderType.takeaway : OrderType.dineIn;

    final payStr = json['paymentMethod'] as String? ?? 'cash';
    PaymentMethod paymentMethod;
    if (payStr == 'qris') {
      paymentMethod = PaymentMethod.qris;
    } else if (payStr == 'warkopPay') {
      paymentMethod = PaymentMethod.warkopPay;
    } else {
      paymentMethod = PaymentMethod.cash;
    }

    return OrderModel(
      orderId: json['orderId'] as String,
      userId: json['userId'] as String?,
      orderDate: json['orderDate'] != null
          ? DateTime.tryParse(json['orderDate'] as String) ?? DateTime.now()
          : DateTime.now(),
      items: itemsList,
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
      tax: (json['tax'] as num?)?.toInt() ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      orderType: orderType,
      tableNumber: json['tableNumber'] as String? ?? 'Meja 01',
      paymentMethod: paymentMethod,
      status: json['status'] as String? ?? 'Diproses',
    );
  }
}
