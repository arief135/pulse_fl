import 'package:flutter/material.dart';
import 'transaction.dart';

/// Identifies which kind of e-money card we read.
///
/// FeliCa-based cards (system codes) cover the vast majority of asian
/// e-money: Suica/PASMO/ICOCA share system 0x0003; nanaco/WAON/Edy use
/// 0xFE00 with different service codes. Unknown cards still display
/// their IDm/UID and basic info.
enum CardBrand {
  suica('Suica', '0003', _suicaColors),
  pasmo('PASMO', '0003', _pasmoColors),
  icoca('ICOCA', '0003', _icocaColors),
  nanaco('nanaco', 'FE00', _nanacoColors),
  waon('WAON', 'FE00', _waonColors),
  edy('Rakuten Edy', 'FE00', _edyColors),
  octopus('Octopus', '8008', _octopusColors),
  unknownFelica('FeliCa Card', null, _unknownColors),
  unknown('Contactless Card', null, _unknownColors);

  final String displayName;
  final String? primarySystemCode;
  final List<Color> Function() colorBuilder;

  const CardBrand(this.displayName, this.primarySystemCode, this.colorBuilder);

  List<Color> get gradientColors => colorBuilder();

  static List<Color> _suicaColors() => const [Color(0xFF0E8C5C), Color(0xFF50C878)];
  static List<Color> _pasmoColors() => const [Color(0xFFE91E63), Color(0xFFFF6B9D)];
  static List<Color> _icocaColors() => const [Color(0xFF2196F3), Color(0xFF42A5F5)];
  static List<Color> _nanacoColors() => const [Color(0xFFFFA000), Color(0xFFFFD54F)];
  static List<Color> _waonColors() => const [Color(0xFF7C4DFF), Color(0xFFB388FF)];
  static List<Color> _edyColors() => const [Color(0xFFBF360C), Color(0xFFFF7043)];
  static List<Color> _octopusColors() => const [Color(0xFF00838F), Color(0xFF26C6DA)];
  static List<Color> _unknownColors() => const [Color(0xFF2A2E63), Color(0xFF6B46C1)];
}

/// The result of a successful NFC read.
class CardData {
  final String id; // hex IDm/UID
  final CardBrand brand;
  final int? balance; // in smallest currency unit (yen, cents)
  final String currency; // e.g. "JPY", "HKD"
  final List<TransactionRecord> transactions;
  final DateTime readAt;
  final Map<String, dynamic> raw; // additional debug data

  const CardData({
    required this.id,
    required this.brand,
    required this.balance,
    required this.currency,
    required this.transactions,
    required this.readAt,
    this.raw = const {},
  });

  /// Friendly partial ID for the card face — last 4 groups of 4 hex.
  String get maskedId {
    if (id.length < 8) return id;
    return '•••• •••• ${id.substring(id.length - 4)}';
  }

  /// Used for Hero animations across screens.
  String get heroTag => 'card-$id';

  CardData copyWith({
    int? balance,
    List<TransactionRecord>? transactions,
    DateTime? readAt,
  }) =>
      CardData(
        id: id,
        brand: brand,
        balance: balance ?? this.balance,
        currency: currency,
        transactions: transactions ?? this.transactions,
        readAt: readAt ?? this.readAt,
        raw: raw,
      );
}
