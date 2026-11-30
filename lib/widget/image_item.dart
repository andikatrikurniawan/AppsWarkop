import 'package:flutter/material.dart';

class ImageItem extends StatelessWidget {
  final double screenWidth;

  const ImageItem({
    super.key,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    final size = screenWidth * 0.22;
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        "images/umkm.png",
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const SizedBox(),
      ),
    );
  }
}