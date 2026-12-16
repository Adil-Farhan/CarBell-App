import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/theme/carbell_colors.dart';
import '../../../shared/widgets/mutexia_credit.dart';

/// A single painter keeps the on-screen preview and both exports identical.
/// Text is shaped by Flutter, including Urdu joining and right-to-left ordering.
class QrSticker extends CustomPainter {
  QrSticker(this.url)
    : matrix = QrImage(
        QrCode.fromData(data: url, errorCorrectLevel: QrErrorCorrectLevel.M),
      );

  final String url;
  final QrImage matrix;
  static const width = 1440;
  static const height = 1800;
  static const english = 'Scan to contact the driver';
  static const urdu = 'ڈرائیور سے رابطے کے لیے اسکین کریں';

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / width, size.height / height);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 1440, 1800),
      Paint()..color = Colors.white,
    );
    void line(
      String text,
      double y,
      double fontSize, {
      bool rtl = false,
      Color color = Colors.black,
    }) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            color: color,
            fontWeight: rtl ? FontWeight.w500 : FontWeight.w800,
          ),
        ),
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      )..layout();
      final scale = math.min(
        1.0,
        math.min(1300 / painter.width, 126 / painter.height),
      );
      canvas.save();
      canvas.translate(
        (width - painter.width * scale) / 2,
        y - painter.height * scale / 2,
      );
      canvas.scale(scale);
      painter.paint(canvas, Offset.zero);
      canvas.restore();
      painter.dispose();
    }

    line('CarBell', 84, 75, color: CarBellColors.primary);
    line(english, 205, 99);
    line(urdu, 327, 88, rtl: true);
    line(MutexiaCredit.label, 1746, 48, color: CarBellColors.secondaryText);
    // Whole modules at export resolution with at least four modules of white margin.
    final count = matrix.moduleCount;
    final unit = (1300 ~/ (count + 8)).toDouble();
    final left = ((width - unit * count) / 2).floorToDouble();
    final top = (1045 - unit * count / 2).floorToDouble();
    final ink = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var y = 0; y < count; y++) {
      for (var x = 0; x < count; x++) {
        if (matrix.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH(left + x * unit, top + y * unit, unit, unit),
            ink,
          );
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(QrSticker oldDelegate) => oldDelegate.url != url;

  Future<Uint8List> png() async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder), const Size(1440, 1800));
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    try {
      return (await image.toByteData(
        format: ui.ImageByteFormat.png,
      ))!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }
}

Uint8List stickerJpeg(Uint8List png) =>
    img.encodeJpg(img.decodePng(png)!, quality: 100);

Future<Uint8List> stickerPdf(Uint8List png, int widthMm) async {
  final doc = pw.Document();
  final art = pw.MemoryImage(png);
  final w = widthMm * PdfPageFormat.mm;
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Center(
        child: pw.Container(
          width: w,
          height: w * 1.25,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400, width: 0.4),
          ),
          child: pw.Image(art, fit: pw.BoxFit.contain),
        ),
      ),
    ),
  );
  return doc.save();
}
