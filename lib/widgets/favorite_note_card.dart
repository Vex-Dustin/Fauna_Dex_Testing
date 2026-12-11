import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/animal.dart';
import '../providers/animal_provider.dart';
import '../screens/detail_screen.dart';
import '../utils/category_style.dart';
import 'animal_circle.dart';
import 'favorite_button.dart';
import 'motion.dart';
import 'note_section.dart';

/// Kartu satwa favorit: info satwa di atas, kotak catatan kesan di bawahnya.
class FavoriteNoteCard extends StatelessWidget {
  final Animal animal;

  const FavoriteNoteCard({super.key, required this.animal});

  @override
  Widget build(BuildContext context) {
    final number = context.read<AnimalProvider>().numberOf(animal.id);
    final style = categoryStyle(animal.category);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => Navigator.push(
              context,
              fadeSlideRoute(DetailScreen(animal: animal)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  AnimalCircle(animal: animal, size: 72),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No.${number.toString().padLeft(4, '0')}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          animal.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          animal.scientificName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(style.emoji),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                animal.origin,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  FavoriteButton(animalId: animal.id, size: 24),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: NoteSection(animal: animal),
          ),
        ],
      ),
    );
  }
}