import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/card_data.dart';
import '../services/card_history.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_card.dart';
import '../widgets/card_visual.dart';
import 'scan_screen.dart';

class CardDetailScreen extends ConsumerWidget {
  final CardData card;
  const CardDetailScreen({super.key, required this.card});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final transactions = card.transactions;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.surfaceGradient),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: false,
                floating: true,
                backgroundColor: Colors.transparent,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: AppTheme.ink100,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    color: AppTheme.ink100,
                    onPressed: () {
                      ref.read(cardHistoryProvider.notifier).remove(card.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CardVisual(card: card),
                      const SizedBox(height: 32),
                      BalanceDisplay(
                        balance: card.balance,
                        currency: card.currency,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Read ${DateFormat.yMMMd().add_jm().format(card.readAt)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Read again'),
                              onPressed: () => Navigator.of(context)
                                  .pushReplacement(MaterialPageRoute(
                                builder: (_) => const ScanScreen(),
                              )),
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton.filledTonal(
                            icon: const Icon(Icons.copy_rounded),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: card.id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Card ID copied'),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppTheme.ink700,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (transactions.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('HISTORY', style: theme.textTheme.labelSmall),
                        Text('${transactions.length} entries',
                            style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              if (transactions.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.ink700.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              color: AppTheme.ink100, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No transaction history is available for this card type.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  sliver: SliverList.builder(
                    itemCount: transactions.length,
                    itemBuilder: (_, i) => TransactionTile(
                      record: transactions[i],
                      currency: card.currency,
                      index: i,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
