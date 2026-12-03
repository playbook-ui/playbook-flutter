import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:playbook/playbook.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('preserves both alternating rows and the last row and column', () async {
    await _expectOriginalPixels(
      size: const Size(15, 15),
      cell: 5,
      transform: (canvas) => canvas
        ..translate(0.25, 0.5)
        ..scale(1.5),
    );
  });

  test('preserves fractional cell edges far from the origin', () async {
    await _expectOriginalPixels(
      size: const Size(23, 450),
      cell: 1.3,
      transform: (canvas) => canvas
        ..translate(0, -630)
        ..scale(1.5)
        ..rotate(0.01),
    );
  });
}

Future<void> _expectOriginalPixels({
  required Size size,
  required double cell,
  required void Function(Canvas) transform,
}) async {
  const color = Color(0x99456678);
  Future<Uint8List> render(void Function(Canvas) draw) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..clipRect(const Rect.fromLTWH(0, 0, 32, 32));
    transform(canvas);
    draw(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(32, 32);
    try {
      return Uint8List.sublistView((await image.toByteData())!);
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
  expect(actual, orderedEquals(expected));
}
