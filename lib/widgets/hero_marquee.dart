import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/animal.dart';
import '../screens/detail_screen.dart';
import 'animal_circle.dart';
import 'motion.dart';

/// Baris atas bergerak ke KANAN, baris bawah ke KIRI (terus-menerus),
/// dan lingkaran besar di tengah berganti satwa otomatis tiap 3 detik.
class HeroMarquee extends StatefulWidget {
  final List<Animal> animals;
  final Animal? featured;

  const HeroMarquee({
    super.key,
    required this.animals,
    required this.featured,
  });

  @override
  State<HeroMarquee> createState() => _HeroMarqueeState();
}

class _HeroMarqueeState extends State<HeroMarquee>
    with SingleTickerProviderStateMixin {
  static const double _speed = 28; // piksel per detik
  static const double _itemExtent = 66;
  static const Duration _centerInterval = Duration(seconds: 3);

  final _topController = ScrollController();
  final _bottomController = ScrollController();
  late final Ticker _ticker;
  Timer? _centerTimer;
  int _centerIndex = 0;

  @override
  void initState() {
    super.initState();

    // Mulai dari "Satwa Hari Ini", lalu berganti ke satwa berikutnya.
    final start = widget.animals.indexWhere((a) => a.id == widget.featured?.id);
    _centerIndex = start < 0 ? 0 : start;

    _ticker = createTicker((elapsed) {
      final offset = elapsed.inMicroseconds / 1000000 * _speed;
      if (_topController.hasClients) _topController.jumpTo(offset);
      if (_bottomController.hasClients) _bottomController.jumpTo(offset);
    })
      ..start();

    _centerTimer = Timer.periodic(_centerInterval, (_) {
      if (!mounted || widget.animals.length < 2) return;
      setState(() => _centerIndex = (_centerIndex + 1) % widget.animals.length);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _centerTimer?.cancel();
    _topController.dispose();
    _bottomController.dispose();
    super.dispose();
  }

  void _open(Animal animal) {
    Navigator.push(context, fadeSlideRoute(DetailScreen(animal: animal)));
  }

  /// reverse: true  -> isi bergerak ke kanan
  /// reverse: false -> isi bergerak ke kiri
  Widget _buildRow(
      List<Animal> items,
      ScrollController controller, {
        required bool reverse,
      }) {
    return Container(
      height: 68,
      color: Colors.blueGrey.withValues(alpha: 0.08),
      child: ListView.builder(
        controller: controller,
        reverse: reverse,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemExtent: _itemExtent,
        itemBuilder: (context, index) {
          final item = items[index % items.length];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
            child: GestureDetector(
              onTap: () => _open(item),
              child: AnimalCircle(animal: item, size: 56, isHighlighted: true),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCenter(Animal current) {
    final isToday = current.id == widget.featured?.id;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 650),
      transitionBuilder: (child, animation) {
        final scale =
        CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.6, end: 1).animate(scale),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        key: ValueKey(current.id),
        onTap: () => _open(current),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimalCircle(animal: current, size: 132, isHighlighted: true),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isToday ? 'Satwa Hari Ini: ${current.name}' : current.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final animals = widget.animals;
    if (animals.isEmpty) return const SizedBox.shrink();

    final current = animals[_centerIndex % animals.length];

    return SizedBox(
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildRow(animals, _topController, reverse: true),
              _buildRow(
                animals.reversed.toList(),
                _bottomController,
                reverse: false,
              ),
            ],
          ),
          _buildCenter(current),
        ],
      ),
    );
  }
}