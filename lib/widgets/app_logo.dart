import 'package:flutter/material.dart';

/// Logo FaunaDex Indonesia (assets/images/logo.png).
/// Di mode gelap logo ditaruh di "pil" terang agar teks hijaunya tetap terbaca.
class AppLogo extends StatelessWidget {
  final double height;
  final VoidCallback? onTap;

  const AppLogo({super.key, this.height = 44, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget logo = Image.asset(
      'assets/images/logo.png',
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Text(
        'FaunaDex Indonesia',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: height * 0.4),
      ),
    );

    if (isDark) {
      logo = Container(
        padding: EdgeInsets.symmetric(
          horizontal: height * 0.2,
          vertical: height * 0.08,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7F0),
          borderRadius: BorderRadius.circular(height * 0.3),
        ),
        child: logo,
      );
    }

    return GestureDetector(onTap: onTap, child: logo);
  }
}