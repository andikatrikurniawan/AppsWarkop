import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../models/model_menu.dart';
import '../providers/cart_provider.dart';
import '../widget/appbar_warkop.dart';

class OrderPage extends StatefulWidget {
  final MenuModel menu;

  const OrderPage({super.key, required this.menu});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  int _qty = 1;
  String _selectedVariant = 'Dingin';
  String _selectedSugar = 'Normal';
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _increaseQty() {
    setState(() => _qty++);
  }

  void _decreaseQty() {
    if (_qty > 1) {
      setState(() => _qty--);
    }
  }

  void _addToCart() {
    final cart = context.read<CartProvider>();

    cart.addToCart(
      widget.menu,
      qty: _qty,
      variant: _selectedVariant,
      sugarLevel: _selectedSugar,
      notes: _notesController.text.trim(),
    );

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "$_qty x ${widget.menu.name} berhasil ditambahkan!",
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryDark,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDrink = widget.menu.category == MenuCategory.minuman;
    final total = widget.menu.price * _qty;

    return Scaffold(
      appBar: AppbarWarkop(
        title: "Detail Menu",
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Image Card
              Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Hero(
                    tag: 'menu_img_${widget.menu.id}',
                    child: Image.asset(
                      widget.menu.image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.coffee, size: 60, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Title, Category & Price
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withAlpha(30),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isDrink ? "Minuman Segar" : "Makanan Lezat",
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                            const SizedBox(width: 2),
                            Text(
                              widget.menu.rating.toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.menu.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyHelper.format(widget.menu.price),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Description
              Text(
                widget.menu.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),

              const Divider(height: 32),

              // Customizations for drinks
              if (isDrink) ...[
                const Text(
                  "Pilihan Suhu",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildChoiceChip(
                      label: "❄️ Dingin / Ice",
                      isSelected: _selectedVariant == 'Dingin',
                      onSelected: () => setState(() => _selectedVariant = 'Dingin'),
                    ),
                    const SizedBox(width: 10),
                    _buildChoiceChip(
                      label: "☕ Panas / Hot",
                      isSelected: _selectedVariant == 'Panas',
                      onSelected: () => setState(() => _selectedVariant = 'Panas'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  "Tingkat Manis (Gula)",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildChoiceChip(
                      label: "Normal (100%)",
                      isSelected: _selectedSugar == 'Normal',
                      onSelected: () => setState(() => _selectedSugar = 'Normal'),
                    ),
                    const SizedBox(width: 8),
                    _buildChoiceChip(
                      label: "Less Sugar (50%)",
                      isSelected: _selectedSugar == 'Less Sugar',
                      onSelected: () => setState(() => _selectedSugar = 'Less Sugar'),
                    ),
                    const SizedBox(width: 8),
                    _buildChoiceChip(
                      label: "No Sugar (0%)",
                      isSelected: _selectedSugar == 'No Sugar',
                      onSelected: () => setState(() => _selectedSugar = 'No Sugar'),
                    ),
                  ],
                ),
                const Divider(height: 32),
              ],

              // Notes for Barista / Kitchen
              const Text(
                "Catatan untuk Pesanan",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                maxLength: 100,
                decoration: InputDecoration(
                  hintText: isDrink
                      ? "Contoh: Jangan terlalu manis, es sedikit..."
                      : "Contoh: Saus dipisah, buat agak garing...",
                  counterText: "",
                  prefixIcon: const Icon(Icons.edit_note_rounded, color: AppColors.primaryLight),
                ),
              ),

              const SizedBox(height: 24),

              // Quantity Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Jumlah Porsi",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _decreaseQty,
                          icon: const Icon(Icons.remove_rounded, color: AppColors.primary),
                          splashRadius: 20,
                        ),
                        Container(
                          constraints: const BoxConstraints(minWidth: 32),
                          alignment: Alignment.center,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              "$_qty",
                              key: ValueKey(_qty),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _increaseQty,
                          icon: const Icon(Icons.add_rounded, color: AppColors.accent),
                          splashRadius: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 80), // Spacing for bottom bar
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(total),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return InkWell(
      onTap: onSelected,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(int total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Total Pembayaran",
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  CurrencyHelper.format(total),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: _addToCart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
              label: const Text(
                "Tambah Pesanan",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}