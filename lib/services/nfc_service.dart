import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';
import 'package:nfc_manager/nfc_manager_ios.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';
import 'package:nfc_manager_felica/nfc_manager_felica.dart';

import '../models/card_data.dart';
import '../models/transaction.dart';
import 'card_parser.dart';

/// One-shot result of a scan attempt.
sealed class ScanResult {
  const ScanResult();
}

class ScanSuccess extends ScanResult {
  final CardData card;
  const ScanSuccess(this.card);
}

class ScanFailure extends ScanResult {
  final String message;
  final Object? error;
  const ScanFailure(this.message, [this.error]);
}

class ScanCancelled extends ScanResult {
  const ScanCancelled();
}

/// Wraps `nfc_manager` and turns a raw tag into a [CardData].
///
/// Platform notes:
/// - Android: tags arrive via reader mode. We poll all relevant techs.
/// - iOS: CoreNFC requires the FeliCa system codes you intend to read
///   to be declared in Info.plist AND in your provisioning profile's
///   entitlements (`com.apple.developer.nfc.readersession.felica.systemcodes`).
class NfcService {
  /// Single-shot scan. Resolves when a tag is read or the user cancels.
  Future<ScanResult> scanOnce({
    String iosAlertMessage = 'Hold your card near the top of your phone.',
  }) async {
    final available = await NfcManager.instance.isAvailable();
    if (!available) {
      return const ScanFailure(
        'NFC is unavailable on this device, or it is turned off in system settings.',
      );
    }

    final completer = Completer<ScanResult>();

    try {
      await NfcManager.instance.startSession(
        pollingOptions: {
          NfcPollingOption.iso14443,
          NfcPollingOption.iso15693,
          NfcPollingOption.iso18092, // FeliCa
        },
        alertMessageIos: iosAlertMessage,
        onDiscovered: (NfcTag tag) async {
          try {
            final card = await _readTag(tag);
            await NfcManager.instance.stopSession(
              alertMessageIos: 'Read complete ✓',
            );
            if (!completer.isCompleted) completer.complete(ScanSuccess(card));
          } catch (e, st) {
            debugPrint('NFC read error: $e\n$st');
            await NfcManager.instance.stopSession(
              errorMessageIos: 'Could not read this card.',
            );
            if (!completer.isCompleted) {
              completer.complete(ScanFailure('Could not read this card.', e));
            }
          }
        },
        onSessionErrorIos: (NfcReaderSessionErrorIos error) async {
          if (!completer.isCompleted) {
            completer.complete(const ScanCancelled());
          }
          return;
        },
      );
    } catch (e) {
      return ScanFailure('Failed to start NFC session.', e);
    }

    return completer.future;
  }

  /// Cancels an in-flight scan (e.g. user backs out of the screen).
  Future<void> cancel() async {
    try {
      await NfcManager.instance.stopSession();
    } catch (_) {/* already stopped */}
  }

  // -- Tag dispatch --------------------------------------------------------

  Future<CardData> _readTag(NfcTag tag) async {
    // Try FeliCa first — covers Suica/PASMO/nanaco/WAON/Edy/Octopus.
    final felica = FeliCa.from(tag);
    if (felica != null) {
      return _readFelica(felica);
    }

    // Fall back to ISO-DEP / MIFARE for non-FeliCa contactless cards.
    final ndef = Ndef.from(tag);
    final iso = IsoDepAndroid.from(tag);
    final mifare = MiFareIos.from(tag);

    final id = _extractId(felica, iso, mifare, ndef);
    return CardData(
      id: id,
      brand: CardBrand.unknown,
      balance: null,
      currency: '',
      transactions: const [],
      readAt: DateTime.now(),
      raw: {
        'note': 'Card type not supported for stored-value read.',
      },
    );
  }

  String _extractId(FeliCa? f, IsoDepAndroid? i, MiFareIos? m, Ndef? n) {
    final bytes = f?.idm ??
      i?.tag.id ??
        m?.identifier ??
        n?.additionalData['identifier'] as Uint8List?;
    if (bytes == null)
      return 'unknown-${DateTime.now().millisecondsSinceEpoch}';
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join();
  }

  // -- FeliCa --------------------------------------------------------------

  Future<CardData> _readFelica(FeliCa felica) async {
    final idmHex = felica.idm
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join();
    final systemCodeHex = felica.systemCode
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join();

    final brand = _classifyFelica(systemCodeHex);

    int? balance;
    List<TransactionRecord> txns = const [];

    switch (brand) {
      case CardBrand.suica:
      case CardBrand.pasmo:
      case CardBrand.icoca:
        final result = await _readSuicaFamily(felica);
        balance = result.balance;
        txns = result.transactions;
      case CardBrand.nanaco:
        balance = await _readNanacoBalance(felica);
      case CardBrand.waon:
        balance = await _readWaonBalance(felica);
      case CardBrand.edy:
        balance = await _readEdyBalance(felica);
      default:
        // Unknown FeliCa — just show its ID.
        break;
    }

    return CardData(
      id: idmHex,
      brand: brand,
      balance: balance,
      currency: 'JPY',
      transactions: txns,
      readAt: DateTime.now(),
      raw: {'systemCode': systemCodeHex},
    );
  }

  CardBrand _classifyFelica(String systemCodeHex) {
    // System codes are the canonical signal, but multiple brands share a
    // code (Suica/PASMO/ICOCA all use 0003). A truly precise classifier
    // would inspect the issuer area in the card's manufacturing parameters;
    // for v1 we group them as "Suica family" and label as Suica generically.
    switch (systemCodeHex.toUpperCase()) {
      case '0003':
        return CardBrand.suica; // Suica family — re-labelled later if needed
      case 'FE00':
        return CardBrand.nanaco; // ambiguous between nanaco/WAON/Edy
      case '8008':
        return CardBrand.octopus;
      default:
        return CardBrand.unknownFelica;
    }
  }

  /// Reads Suica/PASMO/ICOCA history (service 0x090F) — the last record's
  /// balance bytes give the current balance.
  Future<({int? balance, List<TransactionRecord> transactions})>
      _readSuicaFamily(FeliCa felica) async {
    try {
      // Service code 0x090F (read-only history)
      final serviceCode = Uint8List.fromList([0x0F, 0x09]); // little-endian
      final blockList = List<Uint8List>.generate(
        20, // up to 20 most recent transactions
        (i) => Uint8List.fromList([0x80, i]),
      );

      final response = await felica.readWithoutEncryption(
        serviceCodeList: [serviceCode],
        blockList: blockList,
      );

      if (response.statusFlag1 != 0 || response.statusFlag2 != 0) {
        return (balance: null, transactions: <TransactionRecord>[]);
      }

      final txns = CardParser.parseSuicaHistory(response.blockData);
      final balance = txns.isNotEmpty ? txns.first.balanceAfter : null;
      return (balance: balance, transactions: txns);
    } catch (e) {
      debugPrint('Suica read failed: $e');
      return (balance: null, transactions: <TransactionRecord>[]);
    }
  }

  Future<int?> _readNanacoBalance(FeliCa felica) async {
    // nanaco balance lives in service 0x5589, block 0.
    return _readSingleBalance(felica, [0x89, 0x55], offsetLE: 5, length: 3);
  }

  Future<int?> _readWaonBalance(FeliCa felica) async {
    // WAON balance: service 0x6817, block 0, bytes 0-1 LE.
    return _readSingleBalance(felica, [0x17, 0x68], offsetLE: 0, length: 2);
  }

  Future<int?> _readEdyBalance(FeliCa felica) async {
    // Edy balance: service 0x170F, block 0, bytes 0-3 BE.
    try {
      final resp = await felica.readWithoutEncryption(
        serviceCodeList: [
          Uint8List.fromList([0x0F, 0x17])
        ],
        blockList: [
          Uint8List.fromList([0x80, 0x00])
        ],
      );
      if (resp.statusFlag1 != 0) return null;
      final block = resp.blockData.first;
      // Big-endian uint32 at offset 0
      return (block[0] << 24) | (block[1] << 16) | (block[2] << 8) | block[3];
    } catch (_) {
      return null;
    }
  }

  Future<int?> _readSingleBalance(
    FeliCa felica,
    List<int> serviceCodeLE, {
    required int offsetLE,
    required int length,
  }) async {
    try {
      final resp = await felica.readWithoutEncryption(
        serviceCodeList: [Uint8List.fromList(serviceCodeLE)],
        blockList: [
          Uint8List.fromList([0x80, 0x00])
        ],
      );
      if (resp.statusFlag1 != 0) return null;
      final block = resp.blockData.first;
      var value = 0;
      for (var i = 0; i < length; i++) {
        value |= block[offsetLE + i] << (8 * i);
      }
      return value;
    } catch (_) {
      return null;
    }
  }
}
