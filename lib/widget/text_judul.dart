import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../pages/login_page.dart';
import '../providers/auth_provider.dart';

class TextJudul extends StatelessWidget {
  final double screenWidth;

  const TextJudul({
    super.key,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = screenWidth < 600;
    final auth = context.watch<AuthProvider>();
    final userName = auth.currentUser != null
        ? auth.currentUser!.name.split(' ').first
        : 'Sobat Warkop';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedTextKit(
          key: ValueKey(userName),
          totalRepeatCount: 1,
          animatedTexts: [
            TyperAnimatedText(
              'Halo, $userName 👋',
              textStyle: TextStyle(
                fontSize: isMobile ? 15 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              speed: const Duration(milliseconds: 60),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'Waktunya rehat & ngopi santai ☕',
          style: TextStyle(
            fontSize: isMobile ? 11.5 : 13,
            color: Colors.white.withAlpha(220),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            if (!auth.isLoggedIn) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            } else {
              Navigator.push(
                context,
                PageTransition.fadeSlide(const ProfilePage()),
              );
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(40),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withAlpha(70)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_balance_wallet_rounded, size: 14, color: AppColors.accentLight),
                const SizedBox(width: 6),
                Text(
                  auth.isLoggedIn
                      ? "Saldo: ${CurrencyHelper.format(auth.currentUser!.balance)}"
                      : "Masuk / Daftar Akun",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}