import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';

import '../services/card_history.dart';
import '../services/nfc_service.dart';
import '../theme/app_theme.dart';
import '../widgets/scan_animation.dart';
import 'card_detail_screen.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

enum _ScanState { idle, scanning, success, error }

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final _nfc = NfcService();
  _ScanState _state = _ScanState.idle;
  String _hint = 'Hold your card to the back of your phone';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Small delay so the screen transition feels intentional before the
    // system NFC sheet appears on iOS.
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _nfc.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _state = _ScanState.scanning;
      _hint = 'Hold your card to the back of your phone';
      _errorMessage = null;
    });

    final result = await _nfc.scanOnce();
    if (!mounted) return;

    switch (result) {
      case ScanSuccess(:final card):
        await _onSuccess(card);
      case ScanFailure(:final message):
        setState(() {
          _state = _ScanState.error;
          _hint = 'Couldn\'t read that card';
          _errorMessage = message;
        });
        _tryHaptic(FeedbackType.error);
      case ScanCancelled():
        if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _onSuccess(card) async {
    _tryHaptic(FeedbackType.success);
    HapticFeedback.mediumImpact();

    setState(() {
      _state = _ScanState.success;
      _hint = 'Got it';
    });
    ref.read(cardHistoryProvider.notifier).add(card);

    // Let the success animation breathe, then transition.
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: anim,
          child: CardDetailScreen(card: card),
        ),
      ),
    );
  }

  Future<void> _tryHaptic(FeedbackType type) async {
    try {
      if (await Vibrate.canVibrate) Vibrate.feedback(type);
    } catch (_) {/* not all devices/platforms support it */}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.surfaceGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 8,
                left: 8,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: AppTheme.ink100, size: 28),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    ScanAnimation(
                      success: _state == _ScanState.success,
                      error: _state == _ScanState.error,
                    ),
                    const SizedBox(height: 48),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        _hint,
                        key: ValueKey(_hint),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_state == _ScanState.scanning)
                      Text(
                        'Keep it still for a moment.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    if (_state == _ScanState.error && _errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    const Spacer(),
                    if (_state == _ScanState.error)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 32),
                        child: FilledButton(
                          onPressed: _start,
                          child: const Text('Try again'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
