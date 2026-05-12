import 'package:flutter/material.dart';

enum TransactionKind {
  payment('Payment', Icons.shopping_bag_outlined),
  topUp('Top-up', Icons.add_circle_outline),
  transit('Transit', Icons.directions_subway_outlined),
  busTram('Bus / Tram', Icons.directions_bus_outlined),
  vending('Vending', Icons.local_drink_outlined),
  refund('Refund', Icons.undo_outlined),
  other('Other', Icons.swap_horiz);

  final String label;
  final IconData icon;
  const TransactionKind(this.label, this.icon);
}

class TransactionRecord {
  final DateTime? date;
  final int? amount; // signed: negative = spent
  final int? balanceAfter;
  final TransactionKind kind;
  final String? location; // station name, merchant, etc. (when decodable)
  final int sequence;

  const TransactionRecord({
    required this.date,
    required this.amount,
    required this.balanceAfter,
    required this.kind,
    required this.sequence,
    this.location,
  });

  bool get isDebit => (amount ?? 0) < 0;
  bool get isCredit => (amount ?? 0) > 0;
}
