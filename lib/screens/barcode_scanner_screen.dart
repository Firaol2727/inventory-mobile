import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';

/// What the scanner tells the person after a code was read.
class ScanFeedback {
  const ScanFeedback(this.message, {this.error = false});
  final String message;

  /// True when nothing was added (unknown code, out of stock).
  final bool error;
}

/// Full-screen camera that keeps reading barcodes until the person taps Done. Each code read is
/// given to [onCode], which returns the message to show. The same code is ignored for a moment
/// after it is read, so one label held in front of the camera is not counted twice.
class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key, required this.onCode});
  final ScanFeedback Function(String code) onCode;

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  static const _sameCodePause = Duration(milliseconds: 1500);

  final _controller = MobileScannerController();
  ScanFeedback? _feedback;
  String? _lastCode;
  DateTime _lastAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue?.trim();
      if (code == null || code.isEmpty) continue;
      final now = DateTime.now();
      if (code == _lastCode && now.difference(_lastAt) < _sameCodePause) {
        continue;
      }
      _lastCode = code;
      _lastAt = now;
      final feedback = widget.onCode(code);
      if (feedback.error) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
      if (mounted) setState(() => _feedback = feedback);
      // One code per camera frame is enough.
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final feedback = _feedback;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black54,
        foregroundColor: Colors.white,
        title: Text(l10n.salesScanTitle),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              if (state.torchState == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              return IconButton(
                onPressed: _controller.toggleTorch,
                icon: Icon(
                  state.torchState == TorchState.on
                      ? Icons.flash_on_rounded
                      : Icons.flash_off_rounded,
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  l10n.salesScanCameraError,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ),
          ),
          // A frame to aim with. The camera reads the whole picture, not only inside it.
          Center(
            child: Container(
              width: 280,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white70, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: feedback == null
                          ? Colors.black54
                          : feedback.error
                          ? const Color(0xffb54742)
                          : green,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      feedback?.message ?? l10n.salesScanHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.salesScanDone),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
