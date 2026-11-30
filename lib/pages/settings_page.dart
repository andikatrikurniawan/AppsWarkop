import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../widget/appbar_warkop.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationEnabled = true;
  bool _soundEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppbarWarkop(
        title: "Informasi & Pengaturan",
        showBackButton: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner Warung Dayat
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.accent, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(50),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Warung Dayat Official",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Tempat Ngopi, Bersantai & Produktif",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Informasi Warkop",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                _buildInfoTile(
                  icon: Icons.access_time_rounded,
                  title: "Jam Operasional",
                  detail: "Buka Setiap Hari: 08.00 - 23.30 WIB",
                ),
                const Divider(height: 1, indent: 56),
                _buildInfoTile(
                  icon: Icons.location_on_rounded,
                  title: "Lokasi Warkop",
                  detail: "Jl. Pemuda No. 45, Kompleks UMKM Kreatif",
                ),
                const Divider(height: 1, indent: 56),
                _buildInfoTile(
                  icon: Icons.wifi_rounded,
                  title: "Free Wi-Fi High Speed",
                  detail: "SSID: WarkopDayat_5G (Pass: kopienak123)",
                ),
                const Divider(height: 1, indent: 56),
                _buildInfoTile(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: "Kontak WhatsApp Kasir",
                  detail: "+62 812-8888-9999",
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            "Preferensi Aplikasi",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.accent,
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withAlpha(25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.notifications_active_outlined, color: AppColors.primary, size: 20),
                  ),
                  title: const Text("Notifikasi Promo & Pesanan", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text("Dapatkan info promo menarik", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  value: _notificationEnabled,
                  onChanged: (val) => setState(() => _notificationEnabled = val),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.accent,
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withAlpha(25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.volume_up_outlined, color: AppColors.primary, size: 20),
                  ),
                  title: const Text("Suara Notifikasi Pesanan", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text("Bunyi saat status pesanan selesai", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  value: _soundEnabled,
                  onChanged: (val) => setState(() => _soundEnabled = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Center(
            child: Column(
              children: const [
                Text("Warung Dayat Mobile App", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                SizedBox(height: 2),
                Text("Versi 1.0.0 (Build 2026.1)", style: TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String detail,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.accent.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      subtitle: Text(detail, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
    );
  }
}
