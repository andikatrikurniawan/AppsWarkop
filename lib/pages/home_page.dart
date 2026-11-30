import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/model_menu.dart';
import '../widget/appbar_warkop.dart';
import '../widget/enddrawer.dart';
import '../widget/grid_menu.dart';
import '../widget/image_item.dart';
import '../widget/profil_item.dart';
import '../widget/text_judul.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  MenuCategory _selectedCategory = MenuCategory.semua;

  List<MenuModel> _filteredMinuman = [];
  List<MenuModel> _filteredMakanan = [];

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _filteredMinuman = menuMinuman;
    _filteredMakanan = menuMakanan;

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    _animController.forward();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _filterMenu(String keyword) {
    final input = keyword.toLowerCase().trim();

    setState(() {
      _filteredMinuman = menuMinuman.where((menu) {
        return menu.name.toLowerCase().contains(input) ||
            menu.description.toLowerCase().contains(input);
      }).toList();

      _filteredMakanan = menuMakanan.where((menu) {
        return menu.name.toLowerCase().contains(input) ||
            menu.description.toLowerCase().contains(input);
      }).toList();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _filterMenu('');
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Filter by category
    final showMinuman = (_selectedCategory == MenuCategory.semua ||
            _selectedCategory == MenuCategory.minuman) &&
        _filteredMinuman.isNotEmpty;

    final showMakanan = (_selectedCategory == MenuCategory.semua ||
            _selectedCategory == MenuCategory.makanan) &&
        _filteredMakanan.isNotEmpty;

    final isEmpty = !showMinuman && !showMakanan;

    return Scaffold(
      appBar: const AppbarWarkop(title: "Warung Dayat", showBackButton: false),
      endDrawer: const DrawerWidget(),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
            setState(() {
              _filteredMinuman = menuMinuman;
              _filteredMakanan = menuMakanan;
            });
          },
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  // User Greeting & Balance Card (Modern Glassmorphism)
                  RepaintBoundary(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.primaryDark,
                            AppColors.primary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(60),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Subtle background decorative pattern
                          Positioned(
                            right: -20,
                            bottom: -20,
                            child: Icon(
                              Icons.coffee_rounded,
                              size: 110,
                              color: Colors.white.withAlpha(12),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const ProfileItem(),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: TextJudul(screenWidth: screenWidth),
                                ),
                                const SizedBox(width: 8),
                                ImageItem(screenWidth: screenWidth),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Search Bar with Clean Modern Elevation
                  RepaintBoundary(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.divider.withAlpha(120)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(7),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          if (_debounce?.isActive ?? false) _debounce!.cancel();
                          _debounce = Timer(const Duration(milliseconds: 200), () {
                            _filterMenu(value);
                          });
                        },
                        decoration: InputDecoration(
                          hintText: "Cari kopi, pastry, cemilan favorit...",
                          hintStyle: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 13.5,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primaryLight,
                            size: 22,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                                  onPressed: _clearSearch,
                                )
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Animated Promo Banner with Gradient Pulse Look
                  RepaintBoundary(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.accent.withAlpha(35),
                            AppColors.accentOrange.withAlpha(20),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.accent.withAlpha(90), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.accent, AppColors.accentOrange],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withAlpha(70),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.local_offer_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  "Diskon 20% Hari Ini! 🎉",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  "Gunakan pembayaran QRIS / WarkopPay di kasir.",
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Category Filter Tabs (Smooth Spring & Modern Pill)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _buildCategoryChip(
                          label: "Semua Menu",
                          icon: Icons.grid_view_rounded,
                          category: MenuCategory.semua,
                        ),
                        const SizedBox(width: 10),
                        _buildCategoryChip(
                          label: "Kopi & Minuman",
                          icon: Icons.coffee_rounded,
                          category: MenuCategory.minuman,
                        ),
                        const SizedBox(width: 10),
                        _buildCategoryChip(
                          label: "Makanan & Snack",
                          icon: Icons.restaurant_rounded,
                          category: MenuCategory.makanan,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Minuman Section
                  if (showMinuman) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Text(
                              "Kopi & Minuman Segar ☕",
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${_filteredMinuman.length} menu",
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GridMinuman(menuMinuman: _filteredMinuman),
                    const SizedBox(height: 26),
                  ],

                  // Makanan Section
                  if (showMakanan) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Makanan & Cemilan Pilihan 🍽️",
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${_filteredMakanan.length} menu",
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GridMakanan(menuMakanan: _filteredMakanan),
                  ],

                  // Empty State
                  if (isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withAlpha(25),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.search_off_rounded,
                                size: 52,
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Menu tidak ditemukan",
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Coba cari dengan kata kunci lain atau reset pencarian Anda.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: () {
                                _clearSearch();
                                setState(() => _selectedCategory = MenuCategory.semua);
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text("Tampilkan Semua Menu"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required IconData icon,
    required MenuCategory category,
  }) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 14,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.divider,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(50),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha(5),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}