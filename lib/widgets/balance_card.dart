import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/transaction.dart';
import '../theme/app_theme.dart';

/// Large, ungrudging display of the balance. Tabular figures matter here:
/// when balances tick from ¥1,000 to ¥9,999 the columns shouldn't wobble.
class BalanceDisplay extends StatelessWidget {
  final int? balance;
  final String currency;

  const BalanceDisplay({
    super.key,
    required this.balance,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (balance == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('BALANCE',
              style: theme.textTheme.labelSmall),
          const SizedBox(height: 8),
          Text(
            'Not available',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      );
    }

    final formatter = NumberFormat.simpleCurrency(name: currency);
    final formatted = formatter.format(balance);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('BALANCE', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          tween: Tween(begin: 0, end: 1),
          builder: (_, t, __) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 12),
              child: Text(
                formatted,
                style: theme.textTheme.displayLarge?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionRecord record;
  final String currency;
  final int index;

  const TransactionTile({
    super.key,
    required this.record,
    required this.currency,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDebit = record.isDebit;
    final amountStr = record.amount == null
        ? '—'
        : '${isDebit ? '−' : '+'}${NumberFormat.simpleCurrency(name: currency).format(record.amount!.abs())}';
    final dateStr = record.date == null
        ? '—'
        : DateFormat.MMMd().format(record.date!);

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + index * 40),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 20), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                record.kind.icon,
                size: 22,
                color: theme.colorScheme.onSurface.withOpacity(0.85),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.kind.label, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(dateStr, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            Text(
              amountStr,
              style: theme.textTheme.titleMedium?.copyWith(
                color: isDebit
                    ? theme.colorScheme.onSurface
                    : AppTheme.success,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
