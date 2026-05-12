import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The pulsing radar that lives on the scan screen.
///
/// Three concentric rings expand outward from a center glyph, each
/// fading as it grows. When [success] flips to true, the rings collapse
/// and the glyph blooms — that's the "moment of success" the whole app
/// is designed around.
class ScanAnimation extends StatefulWidget {
  final bool success;
  final bool error;
  final double size;

  const ScanAnimation({
    super.key,
    this.success = false,
    this.error = false,
    this.size = 280,
  });

  @override
  State<ScanAnimation> createState() => _ScanAnimationState();
}

class _ScanAnimationState extends State<ScanAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _bloom;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _bloom = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didUpdateWidget(ScanAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.success && !oldWidget.success) {
      _pulse.stop();
      _bloom.forward(from: 0);
    } else if (!widget.success && oldWidget.success) {
      _bloom.reverse();
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _bloom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.error
        ? AppTheme.danger
        : widget.success
            ? AppTheme.success
            : AppTheme.pulse;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulse, _bloom]),
        builder: (_, __) {
          return CustomPaint(
            painter: _ScanPainter(
              pulse: _pulse.value,
              bloom: _bloom.value,
              accent: accent,
              isActive: !widget.success,
            ),
            child: Center(
              child: Transform.scale(
                scale: 1 + _bloom.value * 0.15,
                child: _Glyph(accent: accent, success: widget.success),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  final Color accent;
  final bool success;
  const _Glyph({required this.accent, required this.success});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [accent, accent.withOpacity(0.55)],
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.55),
            blurRadius: 36,
            spreadRadius: 4,
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: anim,
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Icon(
          success ? Icons.check_rounded : Icons.contactless_rounded,
          key: ValueKey(success),
          size: 44,
          color: AppTheme.ink900,
        ),
      ),
    );
  }
}

class _ScanPainter extends CustomPainter {
  final double pulse; // 0..1 looping
  final double bloom; // 0..1 success
  final Color accent;
  final bool isActive;

  _ScanPainter({
    required this.pulse,
    required this.bloom,
    required this.accent,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;

    // Background soft halo
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [accent.withOpacity(0.12), Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    canvas.drawCircle(center, maxR, halo);

    if (!isActive) return;

    // Three rings, staggered in phase
    for (var i = 0; i < 3; i++) {
      final phase = (pulse + i / 3) % 1.0;
      final eased = Curves.easeOut.transform(phase);
      final radius = 50 + eased * (maxR - 60);
      final opacity = (1 - eased) * 0.55;
      final stroke = 2 + (1 - eased) * 2;

      final paint = Paint()
        ..color = accent.withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ScanPainter old) =>
      old.pulse != pulse || old.bloom != bloom || old.accent != accent;
}
