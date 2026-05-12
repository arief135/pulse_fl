import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/card_data.dart';

/// A faux credit-card view of an e-money card. Hero-tagged so it animates
/// smoothly between list and detail screens.
class CardVisual extends StatelessWidget {
  final CardData card;
  final bool compact;
  final VoidCallback? onTap;

  const CardVisual({
    super.key,
    required this.card,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final height = compact ? 200.0 : 220.0;

    return Hero(
      tag: card.heroTag,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 1.586, // ISO/IEC 7810 ID-1 card ratio
            child: Container(
              constraints: BoxConstraints(maxHeight: height),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: card.brand.gradientColors,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: card.brand.gradientColors.last.withOpacity(0.35),
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Subtle texture: diagonal sheen
                  Positioned.fill(
                    child: CustomPaint(painter: _SheenPainter()),
                  ),
                  // NFC wave glyph in the corner
                  Positioned(
                    top: 20,
                    right: 20,
                    child: Transform.rotate(
                      angle: 1.57,
                      child: const Icon(
                        Icons.wifi_rounded,
                        color: Colors.white70,
                        size: 28,
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.brand.displayName.toUpperCase(),
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          card.maskedId,
                          style: GoogleFonts.jetBrainsMono(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'PULSE',
                              style: GoogleFonts.inter(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 3,
                              ),
                            ),
                            Icon(
                              Icons.contactless_rounded,
                              color: Colors.white.withOpacity(0.85),
                              size: 22,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.18),
          Colors.transparent,
          Colors.white.withOpacity(0.06),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
