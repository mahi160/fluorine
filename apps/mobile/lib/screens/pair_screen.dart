import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../connection/pairing_store.dart';
import '../connection/service.dart';
import '../protocol/models.dart';
import 'sessions_screen.dart';

class PairScreen extends StatefulWidget {
  const PairScreen({super.key});
  static const route = '/pair';

  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  final _scanner = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _saving = false;

  Future<void> _detect(BarcodeCapture capture) async {
    if (_saving || !mounted) return;
    var foundCode = false;
    PairingPayload? payload;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value == null) continue;
      foundCode = true;
      payload = parsePairingCode(value);
      if (payload != null) break;
    }
    if (payload == null) {
      if (foundCode) _notice('Not a fluorine code');
      return;
    }

    await _pair(payload);
  }

  Future<void> _pair(PairingPayload payload) async {
    if (_saving || !mounted) return;
    setState(() => _saving = true);
    try {
      await savePairing(payload);
      await requestConnectionPermissions();
      final started = await startService();
      if (!mounted) return;
      if (started is ServiceRequestSuccess) {
        unawaited(
          Navigator.pushReplacementNamed<void, void>(
            context,
            SessionsScreen.route,
          ),
        );
        return;
      }
      _notice('Could not start the connection.', retry: payload);
    } catch (_) {
      if (mounted) _notice('Could not complete pairing.', retry: payload);
    }
    if (mounted) setState(() => _saving = false);
  }

  void _notice(String message, {PairingPayload? retry}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: retry == null
              ? null
              : SnackBarAction(label: 'Retry', onPressed: () => unawaited(_pair(retry))),
        ),
      );
  }

  @override
  void dispose() {
    unawaited(_scanner.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scanner,
            onDetect: _detect,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Text(
                  error.errorCode == MobileScannerErrorCode.permissionDenied
                      ? 'Allow camera access in Android settings to scan.'
                      : 'Camera unavailable. Reopen Fluorine to try again.',
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: _saving
                        ? const Text(
                            'Pairing…',
                            style: TextStyle(color: Colors.white),
                          )
                        : const Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: 'Run '),
                                TextSpan(
                                  text: '/fluorine pair',
                                  style: TextStyle(fontFamily: 'monospace'),
                                ),
                                TextSpan(text: ' in pi'),
                              ],
                            ),
                            style: TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
