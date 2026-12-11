import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/animal_provider.dart';
import '../providers/nav_provider.dart';
import '../utils/category_style.dart';

/// Lembar bawah berisi daftar kategori + jumlah satwanya.
/// Ketuk satu kategori: Pokédex terbuka dengan filter kategori itu.
void showCategorySheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const CategorySheet(),
  );
}

class CategorySheet extends StatelessWidget {
  const CategorySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AnimalProvider>();
    final categories = provider.categories.where((c) => c != 'Semua').toList();

    int countOf(String category) =>
        provider.animals.where((a) => a.category == category).length;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Kategori Satwa',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Ketuk kategori untuk melihat satwanya di Pokédex.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final category in categories)
                  ListTile(
                    leading: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: categoryStyle(category)
                            .color
                            .withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        categoryStyle(category).emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                    title: Text(
                      category,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${countOf(category)} satwa'),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    onTap: () {
                      provider.setCategory(category);
                      context.read<NavProvider>().go(0);
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}