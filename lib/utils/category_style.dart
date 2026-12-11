import 'package:flutter/material.dart';

class CategoryStyle {
  final String emoji;
  final Color color;
  const CategoryStyle(this.emoji, this.color);
}

/// Emoji dan warna untuk tiap kategori hewan.
CategoryStyle categoryStyle(String category) {
  switch (category) {
    case 'Mamalia':
      return const CategoryStyle('🐘', Color(0xFFFF8A3D));
    case 'Burung':
      return const CategoryStyle('🦜', Color(0xFF4FA3FF));
    case 'Reptil':
      return const CategoryStyle('🦎', Color(0xFF4CB944));
    case 'Amfibi':
      return const CategoryStyle('🐸', Color(0xFF1FB5A8));
    case 'Ikan':
      return const CategoryStyle('🐟', Color(0xFF5B6CFF));
    default:
      return const CategoryStyle('🐾', Color(0xFF9B59D0));
  }
}