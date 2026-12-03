import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:playbook/src/scenario_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('preserves checkerboard pixels across canvas transforms', () async {
    const size = Size(37, 53);
    const color = Color(0x99456678);

    for (final (cell, scale, offset) in [(5.0, 1.0, 0.0), (3.2, 2.625, 0.25)]) {
      Future<Uint8List> render(void Function(Canvas) paint) async {
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder)
          ..translate(offset, offset)
          ..scale(scale);
        paint(canvas);
        final picture = recorder.endRecording();
        final image = await picture.toImage(
          (size.width * scale).ceil(),
          (size.height * scale).ceil(),
        );
        try {
          final data = (await image.toByteData())!;
          return Uint8List.sublistView(data);
        } finally {
          image.dispose();
          picture.dispose();
        }
      }

      final expected = await render((canvas) {
        final path = Path();
        for (var row = 0; row <= size.height ~/ cell; row++) {
          for (var column = 0; column <= size.width ~/ cell; column++) {
            final x = column * cell;
            final y = row * cell;
            if ((x ~/ cell).isOdd == (y ~/ cell).isOdd) {
              path.addRect(Rect.fromLTWH(x, y, cell, cell));
            }
          }
        }
        canvas.drawPath(path, Paint()..color = color);
      });
      final painter = CheckeredPainter(rectSize: cell, color: color);
      final actual = await render((canvas) => painter.paint(canvas, size));
      expect(
        actual,
        orderedEquals(expected),
        reason: 'cell=$cell, scale=$scale',
      );
    }
  });
}
