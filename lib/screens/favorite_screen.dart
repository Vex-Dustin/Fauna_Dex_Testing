import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/animal_provider.dart';
import '../providers/favorite_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/favorite_note_card.dart';
import '../widgets/motion.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final animalProvider = context.watch<AnimalProvider>();
    final favProvider = context.watch<FavoriteProvider>();

    final favAnimals = animalProvider.animals
        .where((a) => favProvider.isFavorite(a.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Satwa Favorit (${favAnimals.length})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: favAnimals.isEmpty
          ? const EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'Belum Ada Satwa Favorit',
        subtitle:
        'Ketuk ikon hati pada kartu atau halaman detail satwa untuk menyimpannya di sini.',
      )
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Icon(Icons.edit_note_rounded,
                    size: 18, color: Colors.grey.shade600),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Ketuk kotak catatan di bawah tiap satwa untuk menulis kesanmu.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              itemCount: favAnimals.length,
              itemBuilder: (context, index) {
                final animal = favAnimals[index];
                return FadeSlideIn(
                  key: ValueKey(animal.id),
                  delay: Duration(milliseconds: (index % 6) * 60),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FavoriteNoteCard(animal: animal),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}