import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/animal_provider.dart';
import '../utils/constants.dart';
import '../widgets/animal_card.dart';
import '../widgets/app_logo.dart';
import '../widgets/category_filter.dart';
import '../widgets/dex_toolbar.dart';
import '../widgets/empty_state.dart';
import '../widgets/hero_marquee.dart';
import '../widgets/motion.dart';
import '../widgets/search_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  bool _showSearch = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 16,
        centerTitle: false,
        // Logo menggantikan teks judul. Ketuk logo untuk kembali ke atas.
        title: AppLogo(height: 44, onTap: _scrollToTop),
      ),
      body: Consumer<AnimalProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = provider.filtered;

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    HeroMarquee(
                      animals: provider.animals,
                      featured: provider.featured,
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    DexToolbar(
                      currentSort: provider.sort,
                      onSortChanged: provider.setSort,
                      isSearchOpen: _showSearch,
                      onToggleSearch: () {
                        setState(() {
                          _showSearch = !_showSearch;
                          if (!_showSearch) provider.setQuery('');
                        });
                      },
                    ),
                    // Kotak pencarian membuka/menutup dengan animasi
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      child: _showSearch
                          ? SearchField(onChanged: provider.setQuery)
                          : const SizedBox(width: double.infinity),
                    ),
                    const SizedBox(height: 4),
                    CategoryFilter(
                      categories: provider.categories,
                      selected: provider.selectedCategory,
                      onSelected: provider.setCategory,
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              if (list.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Satwa Tidak Ditemukan',
                    subtitle: 'Coba gunakan kata kunci atau filter kategori lain.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid(
                    gridDelegate: animalGridDelegate,
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final animal = list[index];
                        // Kartu muncul bertahap (fade + naik)
                        return FadeSlideIn(
                          key: ValueKey(animal.id),
                          delay: Duration(milliseconds: (index % 8) * 50),
                          child: AnimalCard(animal: animal),
                        );
                      },
                      childCount: list.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}