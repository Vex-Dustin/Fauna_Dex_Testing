import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorite_provider.dart';

class FavoriteButton extends StatelessWidget {
  final String animalId;
  final double size;

  const FavoriteButton({
    super.key,
    required this.animalId,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoriteProvider>(
      builder: (context, favProvider, _) {
        final isFav = favProvider.isFavorite(animalId);
        return InkWell(
          customBorder: const CircleBorder(),
          onTap: () => favProvider.toggleFavorite(animalId),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            // Hati "membal" saat berganti status
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.elasticOut,
                ),
                child: child,
              ),
              child: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(isFav),
                color: isFav ? Colors.redAccent : Colors.grey,
                size: size,
              ),
            ),
          ),
        );
      },
    );
  }
}