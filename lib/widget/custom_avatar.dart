import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CustomAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String name;
  final double size;
  final Color borderColor;
  final double borderWidth;
  final bool showGlow;
  final VoidCallback? onTap;

  const CustomAvatar({
    super.key,
    required this.avatarUrl,
    required this.name,
    this.size = 56,
    this.borderColor = Colors.white,
    this.borderWidth = 2,
    this.showGlow = false,
    this.onTap,
  });

  String _getInitials(String input) {
    final clean = input.trim();
    if (clean.isEmpty) return "W";
    final parts = clean.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    }
    return clean[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveInitials = _getInitials(name);
    final hasValidUrl = avatarUrl != null && avatarUrl!.trim().isNotEmpty;

    Widget avatarContent;

    if (!hasValidUrl) {
      avatarContent = _buildInitialsFallback(effectiveInitials);
    } else if (avatarUrl!.startsWith('http://') || avatarUrl!.startsWith('https://')) {
      avatarContent = Image.network(
        avatarUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildInitialsFallback(effectiveInitials),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppColors.primary.withAlpha(40),
            child: Center(
              child: SizedBox(
                width: size * 0.35,
                height: size * 0.35,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.accent,
                ),
              ),
            ),
          );
        },
      );
    } else {
      // Local asset
      avatarContent = Image.asset(
        avatarUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildInitialsFallback(effectiveInitials),
      );
    }

    final avatarWidget = RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: showGlow
              ? [
                  BoxShadow(
                    color: AppColors.accent.withAlpha(90),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: ClipOval(child: avatarContent),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: avatarWidget,
      );
    }

    return avatarWidget;
  }

  Widget _buildInitialsFallback(String initials) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryLight,
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.38,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
