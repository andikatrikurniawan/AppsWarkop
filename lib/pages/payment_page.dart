import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../widget/appbar_warkop.dart';
import 'order_success_page.dart';

class PaymentPage extends StatefulWidget {
  final List<CartModel> items;
  final int total;

  const PaymentPage({
    super.key,
    required this.items,
    required this.total,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  OrderType _orderType = OrderType.dineIn;
  String _selectedTable = "Meja 05";
  PaymentMethod _selectedPayment = PaymentMethod.qris;

  final List<String> _tableList = [
    "Meja 01",
    "Meja 02",
    "Meja 03",
    "Meja 04",
    "Meja 05",
    "Meja 06",
    "Meja 07",
    "Meja 08",
    "Meja 09",
    "Meja 10",
  ];

  void _processPayment() {
    final auth = context.read<AuthProvider>();

    if (_selectedPayment == PaymentMethod.warkopPay) {
      final userBalance = auth.currentUser?.balance ?? 0;
      if (userBalance < widget.total) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: const Text("Saldo WarkopPay Kurang", style: TextStyle(fontWeight: FontWeight.bold)),
            content: Text(
              "Saldo Anda saat ini ${CurrencyHelper.format(userBalance)}. Silakan isi saldo terlebih dahulu atau gunakan metode bayar lain.",
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Tutup")),
            ],
          ),
        );
        return;
      }
    }

    if (_selectedPayment == PaymentMethod.qris) {
      _showQrisDialog();
    } else {
      _completeOrder();
    }
  }

  void _showQrisDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("Pembayaran QRIS", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Icon(Icons.qr_code_2_rounded, color: AppColors.accent, size: 28),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "NMID: ID102003849182 • Warung Dayat",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 16),
              // Simulated QR code
              Container(
                width: 190,
                height: 190,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'images/logo_warkop.png',
                      height: 50,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.qr_code, size: 60),
                    ),
                    const SizedBox(height: 8),
                    const Icon(Icons.qr_code_rounded, size: 80, color: AppColors.textPrimary),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                CurrencyHelper.format(widget.total),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Scan menggunakan BCA, Gopay, OVO, Dana, ShopeePay",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                _completeOrder();
              },
              child: const Text("Simulasikan Bayar Sukses", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _completeOrder() async {
    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();

    if (_selectedPayment == PaymentMethod.warkopPay && auth.currentUser != null) {
      await auth.deductBalance(widget.total);
    }

    if (auth.currentUser != null) {
      final earnedPoints = (widget.total / 1000).floor();
      await auth.addPoints(earnedPoints);
    }

    final newOrder = await cart.checkoutOrder(
      orderType: _orderType,
      tableNumber: _orderType == OrderType.dineIn ? _selectedTable : "Bungkus",
      paymentMethod: _selectedPayment,
      userId: auth.currentUser?.id,
    );

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSuccessPage(order: newOrder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userBalance = auth.currentUser?.balance ?? 0;

    return Scaffold(
      appBar: const AppbarWarkop(
        title: "Metode Pembayaran",
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Type Toggle
              const Text(
                "Tipe Pemesanan",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildTypeCard(
                      title: "Makan di Tempat",
                      subtitle: "Dine-In",
                      icon: Icons.storefront_rounded,
                      isSelected: _orderType == OrderType.dineIn,
                      onTap: () => setState(() => _orderType = OrderType.dineIn),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTypeCard(
                      title: "Bawa Pulang",
                      subtitle: "Takeaway",
                      icon: Icons.shopping_bag_rounded,
                      isSelected: _orderType == OrderType.takeaway,
                      onTap: () => setState(() => _orderType = OrderType.takeaway),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Table Selection (if Dine-In)
              if (_orderType == OrderType.dineIn) ...[
                const Text(
                  "Pilih Nomor Meja Anda",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedTable,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                      items: _tableList.map((table) {
                        return DropdownMenuItem<String>(
                          value: table,
                          child: Row(
                            children: [
                              const Icon(Icons.table_restaurant_rounded, size: 20, color: AppColors.accent),
                              const SizedBox(width: 12),
                              Text(table, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedTable = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Ringkasan Menu Singkat
              const Text(
                "Rincian Pesanan",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    ...widget.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "${item.qty}x ${item.menu.name}",
                                style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                              ),
                            ),
                            Text(
                              CurrencyHelper.format(item.totalPrice),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Total Tagihan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(
                          CurrencyHelper.format(widget.total),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.accent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Payment Methods
              const Text(
                "Pilih Metode Pembayaran",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),

              _buildPaymentOption(
                method: PaymentMethod.qris,
                icon: Icons.qr_code_scanner_rounded,
                title: "QRIS Instant (Gopay/OVO/Dana/BCA)",
                subtitle: "Tampilkan QR code dan scan langsung",
              ),
              const SizedBox(height: 10),

              _buildPaymentOption(
                method: PaymentMethod.cash,
                icon: Icons.payments_rounded,
                title: "Bayar Tunai di Kasir",
                subtitle: "Bayar di meja kasir setelah memesan",
              ),
              const SizedBox(height: 10),

              _buildPaymentOption(
                method: PaymentMethod.warkopPay,
                icon: Icons.account_balance_wallet_rounded,
                title: "WarkopPay (Saldo Member)",
                subtitle: auth.isLoggedIn
                    ? "Sisa Saldo: ${CurrencyHelper.format(userBalance)}"
                    : "Silakan masuk untuk menggunakan saldo",
                badge: auth.isLoggedIn
                    ? (userBalance >= widget.total ? "Cukup" : "Kurang")
                    : "Belum Masuk",
              ),

              const SizedBox(height: 32),

              // Button Konfirmasi Bayar
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _processPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        "Bayar Sekarang (${CurrencyHelper.format(widget.total)})",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : AppColors.primary, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.white70 : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required PaymentMethod method,
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
  }) {
    final isSelected = _selectedPayment == method;
    return InkWell(
      onTap: () => setState(() => _selectedPayment = method),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent.withAlpha(25) : AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: isSelected ? AppColors.accent : AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: badge == "Cukup" ? AppColors.success.withAlpha(25) : AppColors.error.withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: badge == "Cukup" ? AppColors.success : AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.accent : Colors.grey.shade400,
                  width: isSelected ? 6 : 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}