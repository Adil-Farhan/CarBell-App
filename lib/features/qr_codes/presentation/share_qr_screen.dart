import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/carbell_colors.dart';
import 'qr_sticker.dart';

class ShareQrScreen extends StatefulWidget {
  const ShareQrScreen({super.key, required this.publicUrl});
  final String publicUrl;

  @override
  State<ShareQrScreen> createState() => _ShareQrScreenState();
}

class _ShareQrScreenState extends State<ShareQrScreen> {
  late final sticker = QrSticker(widget.publicUrl);
  bool pdf = true;
  int width = 80;
  bool busy = false;

  Future<void> share() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final png = await sticker.png();
      final mm = width;
      final data = pdf
          ? await compute(_makePdf, (png, mm))
          : await compute(stickerJpeg, png);
      if (!mounted) return;
      final name = pdf ? 'CarBell-${mm}mm.pdf' : 'CarBell.jpg';
      final result = await SharePlus.instance.share(
        ShareParams(
          title: 'Share CarBell sticker',
          files: [
            XFile.fromData(
              data,
              mimeType: pdf ? 'application/pdf' : 'image/jpeg',
              name: name,
            ),
          ],
          fileNameOverrides: [name],
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        throw StateError('Share sheet unavailable');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not share this sticker. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  static Future<Uint8List> _makePdf((Uint8List, int) args) =>
      stickerPdf(args.$1, args.$2);

  @override
  Widget build(BuildContext context) {
    final host = Uri.tryParse(widget.publicUrl)?.host;
    final local = ['localhost', '127.0.0.1', '::1', '10.0.2.2'].contains(host);
    return Scaffold(
      appBar: AppBar(title: const Text('Share QR code')),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xffe8eef6),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 260),
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x2410223d),
                                blurRadius: 12,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Semantics(
                            image: true,
                            label: '${QrSticker.english}. ${QrSticker.urdu}',
                            child: AspectRatio(
                              aspectRatio: 0.8,
                              child: ClipRect(
                                child: CustomPaint(painter: sticker),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (local)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Text(
                      'Test QR only. This link is local and will not work on other phones. Generate a public QR before printing.',
                      style: TextStyle(
                        color: Color(0xff8a4b00),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: true, label: Text('PDF')),
                    ButtonSegment(value: false, label: Text('JPEG')),
                  ],
                  selected: {pdf},
                  onSelectionChanged: busy
                      ? null
                      : (v) => setState(() => pdf = v.single),
                ),
                const SizedBox(height: 16),
                if (pdf) ...[
                  Text(
                    'Sticker size',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      for (final mm in [80, 120])
                        ChoiceChip(
                          label: Text('${mm ~/ 10} × ${(mm * QrSticker.height ~/ QrSticker.width) ~/ 10} cm'),
                          selected: width == mm,
                          onSelected: busy
                              ? null
                              : (_) => setState(() => width = mm),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  pdf
                      ? 'Print on A4 at actual size (100%). Cut along the grey outline.'
                      : 'High-resolution image · 1440 × 1800 pixels. Send as a file to preserve quality.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: busy ? null : share,
                  icon: busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_outlined),
                  label: Text(
                    busy
                        ? 'Preparing…'
                        : pdf
                        ? 'Share PDF'
                        : 'Share JPEG',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your name, vehicle details and phone number stay private.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CarBellColors.secondaryText,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
