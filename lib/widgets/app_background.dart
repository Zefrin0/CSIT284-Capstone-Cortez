import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Soft gradient background with drifting blobs and slowly rising
/// medical icons. The animation loop is seamless (every motion uses a whole
/// number of cycles per loop).
class AppBackground extends StatefulWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _Particle {
  const _Particle(this.x, this.phase, this.cycles, this.size, this.icon);

  final double x; // 0..1 across the width
  final double phase; // 0..1 start offset
  final int cycles; // whole number of rises per loop (speed)
  final double size;
  final IconData icon;
}

class _AppBackgroundState extends State<AppBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  static const _particles = <_Particle>[
    _Particle(0.08, 0.00, 1, 18, Icons.add),
    _Particle(0.22, 0.45, 2, 14, Icons.favorite),
    _Particle(0.38, 0.20, 1, 22, Icons.add),
    _Particle(0.55, 0.70, 2, 12, Icons.favorite),
    _Particle(0.68, 0.10, 1, 20, Icons.add),
    _Particle(0.82, 0.55, 2, 16, Icons.add),
    _Particle(0.92, 0.85, 1, 14, Icons.favorite),
    _Particle(0.46, 0.92, 1, 16, Icons.add),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFDFF1EA),
                  Color(0xFFF4F8F6),
                  Colors.white,
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => LayoutBuilder(
                  builder: (context, box) =>
                      _buildLayer(primary, box.maxWidth, box.maxHeight),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(child: widget.child),
      ],
    );
  }

  Widget _buildLayer(Color primary, double w, double h) {
    final a = _controller.value * 2 * math.pi;

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          top: -80 + math.cos(a) * 24,
          right: -60 + math.sin(a) * 30,
          child: _blob(primary, 240 + math.sin(a) * 14, 0.10),
        ),
        Positioned(
          bottom: -100 + math.sin(a) * 28,
          left: -80 + math.cos(a) * 36,
          child: _blob(primary, 300 + math.cos(a) * 18, 0.08),
        ),
        Positioned(
          top: h * 0.45 + math.sin(a) * 40,
          left: -50 + math.cos(a * 2) * 20,
          child: _blob(primary, 140, 0.06),
        ),
        for (final p in _particles) _particle(primary, p, w, h),
      ],
    );
  }

  Widget _particle(Color color, _Particle p, double w, double h) {
    final t = (_controller.value * p.cycles + p.phase) % 1.0;
    final y = h * (1 - t) - p.size;
    final x = w * p.x + math.sin(t * 2 * math.pi * 2) * 14;
    final opacity = math.sin(t * math.pi) * 0.22;

    return Positioned(
      left: x,
      top: y,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: math.sin(t * 2 * math.pi) * 0.4,
          child: Icon(p.icon, size: p.size, color: color),
        ),
      ),
    );
  }

  Widget _blob(Color color, double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
    );
  }
}
