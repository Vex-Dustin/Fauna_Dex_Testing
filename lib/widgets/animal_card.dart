import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/animal.dart';
import '../providers/animal_provider.dart';
import '../screens/detail_screen.dart';
import '../utils/category_style.dart';
import 'animal_circle.dart';
import 'favorite_button.dart';
import 'motion.dart';

class AnimalCard extends StatelessWidget {
  final Animal animal;

  const AnimalCard({super.key, required this.animal});

  @override
  Widget build(BuildContext context) {
    final number = context.read<AnimalProvider>().numberOf(animal.id);
    final style = categoryStyle(animal.category);
    final formattedNum = 'No.${number.toString().padLeft(4, '0')}';

    return TapScale(
      onTap: () => Navigator.push(
        context,
        fadeSlideRoute(DetailScreen(animal: animal)),
      ),
      child: Card(
        elevation: 1.5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formattedNum,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: style.color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          style.emoji,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 4),
                      FavoriteButton(animalId: animal.id, size: 18),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                animal.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              AnimalCircle(animal: animal, size: 105),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}