import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/repositories/gate_pass_scan_source.dart';
import 'gate_pass_scan_result_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Scans a tenant's gate-pass QR code and hands off to
/// [GatePassScanResultScreen], which actually validates it against the
/// backend — this screen only reads the code off the camera feed. [source]
/// decides which account scans with (a signed-in Staff member vs. the
/// owner's own session, for properties with no separate Staff account) —
/// see [GatePassScanSource].
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key, required this.source});

  final GatePassScanSource source;

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final _controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The QR code a tenant actually shows at the gate encodes a full web URL
  /// (`.../admin/hostel-owner/gate-passes/verify?token=...`, see
  /// PgManagement\Controller\GatePassController::buildQrDataUri()), not a
  /// bare token — so the scanned value's `token` query param is extracted
  /// here, falling back to treating the whole scanned value as the token
  /// itself if it isn't a URL (e.g. a token typed/tested directly).
  String _extractToken(String scanned) {
    final uri = Uri.tryParse(scanned);
    final queryToken = uri?.queryParameters['token'];
    if (queryToken != null && queryToken.isNotEmpty) return queryToken;

    return scanned;
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final value = capture.barcodes.firstOrNull?.rawValue;
    if (value == null || value.isEmpty) return;

    _handled = true;
    final token = _extractToken(value);
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => GatePassScanResultScreen(qrToken: token, source: widget.source)))
        .then((_) {
      // Allow scanning again once the result screen is popped.
      if (mounted) setState(() => _handled = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Gate Pass'),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, state, child) {
                return Icon(state.torchState == TorchState.on ? LucideIcons.zap : LucideIcons.zap_off);
              },
            ),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Text(
              'Point the camera at the tenant\'s gate pass QR code',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, shadows: [Shadow(blurRadius: 4, color: Colors.black)]),
            ),
          ),
        ],
      ),
    );
  }
}

extension on List<Barcode> {
  Barcode? get firstOrNull => isEmpty ? null : first;
}
