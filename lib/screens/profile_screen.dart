import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/animal_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/nav_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/category_sheet.dart';
import '../widgets/motion.dart';
import '../widgets/profile_header.dart';
import '../widgets/stat_card.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final nav = context.read<NavProvider>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Favorit dan catatanmu tetap tersimpan dan akan muncul lagi saat kamu masuk.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (ok == true) {
      nav.go(0); // akun berikutnya mulai dari tab Pokédex
      await auth.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final themeProvider = context.watch<ThemeProvider>();
    final animalProvider = context.watch<AnimalProvider>();
    final favProvider = context.watch<FavoriteProvider>();

    // Saat logout, layar ini sempat dibangun ulang sebelum hilang.
    if (user == null) return const SizedBox.shrink();

    final totalAnimals = animalProvider.animals.length;
    final totalFavorites = favProvider.count;
    final totalCategories = animalProvider.categories.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil Penjelajah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            FadeSlideIn(
              child: ProfileHeader(
                name: user.name,
                bio: user.bio,
                avatarEmoji: user.avatarEmoji,
                onEdit: () => Navigator.push(
                  context,
                  fadeSlideRoute(const EditProfileScreen()),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FadeSlideIn(
              delay: const Duration(milliseconds: 100),
              child: Row(
                children: [
                  StatCard(
                    label: 'Total Satwa',
                    value: '$totalAnimals',
                    icon: Icons.pets,
                    color: Colors.green,
                    // Buka Pokédex tanpa filter
                    onTap: () {
                      animalProvider.setCategory('Semua');
                      context.read<NavProvider>().go(0);
                    },
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    label: 'Difavoritkan',
                    value: '$totalFavorites',
                    icon: Icons.favorite,
                    color: Colors.redAccent,
                    onTap: () => context.read<NavProvider>().go(1),
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    label: 'Kategori',
                    value: '$totalCategories',
                    icon: Icons.category,
                    color: Colors.blueAccent,
                    onTap: () => showCategorySheet(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FadeSlideIn(
              delay: const Duration(milliseconds: 200),
              child: Card(
                child: SwitchListTile(
                  secondary: Icon(
                    themeProvider.isDarkMode
                        ? Icons.dark_mode
                        : Icons.light_mode,
                  ),
                  title: const Text('Mode Gelap (Dark Mode)'),
                  subtitle:
                  const Text('Ubah tampilan aplikasi menjadi ramah mata'),
                  value: themeProvider.isDarkMode,
                  onChanged: themeProvider.toggleTheme,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FadeSlideIn(
              delay: const Duration(milliseconds: 280),
              child: Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.alternate_email),
                      title: const Text('Akun'),
                      subtitle: Text(user.email),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text(
                        'Keluar',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}