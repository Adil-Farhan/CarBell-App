import 'package:carbell_app/app/theme/carbell_theme.dart';
import 'package:carbell_app/features/qr_codes/presentation/qr_sticker.dart';
import 'package:carbell_app/features/qr_codes/presentation/share_qr_screen.dart';
import 'package:carbell_app/features/requests/presentation/requests_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  const link =
      'https://carbell.example/q/0000000000000000000000000000000000000000000';
  for (final size in [
    const Size(320, 568),
    const Size(568, 320),
    const Size(393, 851),
  ]) {
    testWidgets('Sticker and response sheet fit $size with enlarged text', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      Widget app(Widget child) => MaterialApp(
        theme: CarBellTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: const TextScaler.linear(1.5),
          ),
          child: child,
        ),
      );
      await tester.pumpWidget(app(const ShareQrScreen(publicUrl: link)));
      await tester.scrollUntilVisible(
        find.text('JPEG'),
        125,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('JPEG'));
      await tester.tap(find.text('JPEG'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Share JPEG'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Share JPEG'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(app(const Scaffold(body: ResponseSheet())));
      for (final label in [
        'Coming now',
        '2 min',
        '5 min',
        '15 min',
        'Resolved',
        'More responses',
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.text('More responses'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Unable to respond'));
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Local QR displays a printing warning', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ShareQrScreen(publicUrl: 'http://localhost:5192/q/test'),
      ),
    );
    expect(find.textContaining('Test QR only'), findsOneWidget);
  });
  testWidgets('Both exports preserve the complete QR and white margin', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final sticker = QrSticker(link);
      final png = await sticker.png();
      final image = img.decodeJpg(stickerJpeg(png))!;
      expect([image.width, image.height], [1440, 1800]);
      // The footer is below the QR quiet zone.
      expect(
        List.generate(
          1000,
          (i) => image.getPixel(220 + i, 1746).r,
        ).where((r) => r < 180).length,
        greaterThan(20),
      );
      final n = sticker.matrix.moduleCount;
      final u = 1300 ~/ (n + 8);
      for (var y = -4; y < n + 4; y++) {
        for (var x = -4; x < n + 4; x++) {
          final expected =
              x >= 0 && y >= 0 && x < n && y < n && sticker.matrix.isDark(y, x);
          final pixel = image.getPixel(
            720 + ((x - n / 2 + .5) * u).round(),
            1045 + ((y - n / 2 + .5) * u).round(),
          );
          expect(pixel.r < 128, expected);
        }
      }
      for (final width in [80, 120]) {
        final data = await stickerPdf(png, width);
        expect(String.fromCharCodes(data.take(5)), '%PDF-');
      }
    });
    expect(tester.takeException(), isNull);
  });
}
