import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/card_history.dart';
import '../../theme/app_theme.dart';
import '../../widgets/card_visual.dart';
import '../card_detail_screen.dart';
import '../scan_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(cardHistoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.surfaceGradient),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PULSE',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppTheme.pulseSoft,
                                letterSpacing: 4,
                              )),
                          const SizedBox(height: 4),
                          Text('Good to see you.',
                              style: theme.textTheme.headlineMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Tap a card to read its balance.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.info_outline),
                        color: AppTheme.ink100,
                        onPressed: () => _showAbout(context),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                sliver: SliverToBoxAdapter(child: _ScanCTA()),
              ),
              if (history.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text('RECENT CARDS',
                        style: theme.textTheme.labelSmall),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                sliver: SliverList.separated(
                  itemCount: history.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (_, i) {
                    final card = history[i];
                    return CardVisual(
                      card: card,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CardDetailScreen(card: card),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (history.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.ink800,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppTheme.ink100.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text('About Pulse',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text(
              'Pulse reads the balance and recent history stored on '
              'contactless e-money cards using your phone\'s NFC. '
              'Everything happens on-device — your card data never '
              'leaves your phone.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Text(
              'Supports Suica, PASMO, ICOCA, nanaco, WAON, Edy, Octopus '
              'and other FeliCa-based cards.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanCTA extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: () => Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, anim, __) => FadeTransition(
            opacity: anim,
            child: const ScanScreen(),
          ),
          transitionDuration: const Duration(milliseconds: 280),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: AppTheme.pulseGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppTheme.pulse.withOpacity(0.35),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.contactless_rounded,
                size: 44, color: AppTheme.ink900),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Scan a card',
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink900,
                        letterSpacing: -0.3,
                      )),
                  const SizedBox(height: 2),
                  Text('Hold it to the back of your phone.',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppTheme.ink900.withOpacity(0.7),
                      )),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded,
                color: AppTheme.ink900, size: 24),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.credit_card_off_rounded,
                size: 56, color: AppTheme.ink100.withOpacity(0.25)),
            const SizedBox(height: 16),
            Text(
              'No cards yet.',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.ink100.withOpacity(0.7),
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tap "Scan a card" to read your first one.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
