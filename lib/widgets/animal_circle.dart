import 'package:flutter/material.dart';
import '../models/animal.dart';
import '../utils/category_style.dart';
import '../utils/constants.dart';

class AnimalCircle extends StatelessWidget {
  final Animal animal;
  final double size;
  final bool isHighlighted;

  const AnimalCircle({
    super.key,
    required this.animal,
    this.size = 110,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = categoryStyle(animal.category);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isHighlighted
            ? Colors.white
            : style.color.withValues(alpha: 0.14),
        border: isHighlighted
            ? Border.all(color: Colors.grey.shade300, width: 3)
            : null,
        boxShadow: isHighlighted
            ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ]
            : null,
      ),
      padding: EdgeInsets.all(kCutoutImages ? size * 0.12 : 6),
      child: ClipOval(
        child: Image.asset(
          animal.image,
          fit: kCutoutImages ? BoxFit.contain : BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Text(
                style.emoji,
                style: TextStyle(fontSize: size * 0.42),
              ),
            );
          },
        ),
      ),
    );
  }
}