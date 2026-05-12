import 'dart:typed_data';

import '../models/transaction.dart';

/// Decodes the binary record formats used by stored-value cards.
///
/// Suica record format (service 0x090F, 16 bytes per record):
///   byte 0    terminal type   (0x05 bus, 0x16 vending, 0x1B gate, …)
///   byte 1    process type    (0x01 fare, 0x02 charge, 0x46 vending, …)
///   bytes 2-3 unused / device
///   bytes 4-5 packed date     (YYYYYYY MMMM DDDDD)
///   bytes 6-9 in/out station codes OR shop info (depends on terminal)
///   bytes 10-11 balance       (little-endian uint16, yen)
///   bytes 12-13 sequence no.  (big-endian)
///   bytes 14-15 region/info
class CardParser {
  CardParser._();

  static List<TransactionRecord> parseSuicaHistory(List<Uint8List> blocks) {
    final records = <TransactionRecord>[];
    int? previousBalance;

    for (var i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (b.length < 16) continue;

      final terminal = b[0];
      final process = b[1];
      final dateRaw = (b[4] << 8) | b[5];
      final balance = b[10] | (b[11] << 8);
      final sequence = (b[12] << 8) | b[13];

      // All-zero block = unwritten slot. Skip.
      if (b.every((x) => x == 0)) continue;

      final date = _decodeSuicaDate(dateRaw);
      final amount = previousBalance == null ? null : balance - previousBalance;
      previousBalance = balance;

      records.add(TransactionRecord(
        date: date,
        amount: amount,
        balanceAfter: balance,
        kind: _kindFor(terminal, process),
        sequence: sequence,
      ));
    }
    return records;
  }

  static DateTime? _decodeSuicaDate(int raw) {
    if (raw == 0) return null;
    final year = 2000 + ((raw >> 9) & 0x7F);
    final month = (raw >> 5) & 0x0F;
    final day = raw & 0x1F;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    try {
      return DateTime(year, month, day);
    } catch (_) {
      return null;
    }
  }

  static TransactionKind _kindFor(int terminal, int process) {
    // Charge / top-up codes (process)
    const topUpCodes = {0x02, 0x06, 0x0C, 0x11};
    if (topUpCodes.contains(process)) return TransactionKind.topUp;

    // Terminal-based classification
    switch (terminal) {
      case 0x05: // Bus
      case 0xC7:
      case 0xC8:
        return TransactionKind.busTram;
      case 0x16: // Vending machine
      case 0x32:
        return TransactionKind.vending;
      case 0x1B: // Automatic gate
      case 0x12:
        return TransactionKind.transit;
      case 0xC0: // Retail / point of sale
      case 0xC1:
      case 0xC2:
      case 0xC3:
        return TransactionKind.payment;
    }

    if (process == 0x04 || process == 0x46) return TransactionKind.payment;
    return TransactionKind.other;
  }
}
