import 'package:flutter/material.dart';
import 'package:playbook/src/scenario.dart';

typedef ScenarioWidgetBuilder = Widget Function(
  BuildContext context,
  Widget child,
);

class ScenarioWidget extends StatelessWidget {
  const ScenarioWidget({
    super.key,
    required this.scenario,
    this.canvasColor,
    this.checkeredColor,
    this.checkeredRectSize,
    this.builder,
    required this.useMaterial,
  });

  final Color? canvasColor;
  final Color? checkeredColor;
  final double? checkeredRectSize;
  final bool useMaterial;
  final Scenario scenario;
  final ScenarioWidgetBuilder? builder;

  @override
  Widget build(BuildContext context) {
    final child = Align(
      alignment: scenario.alignment,
      child: builder?.call(context, scenario.child) ?? scenario.child,
    );

    final color = checkeredColor != null ? canvasColor : null;
    final content = checkeredColor != null
        ? Checkered(
            rectSize: checkeredRectSize ?? 5,
            color: checkeredColor!,
            child: child,
          )
        : child;

    return useMaterial
        ? Material(
            color: color,
            child: content,
          )
        : Container(
            color: color,
            child: content,
          );
  }
}

class Checkered extends StatelessWidget {
  const Checkered({
    super.key,
    required this.rectSize,
    required this.color,
    required this.child,
  });

  final double rectSize;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: CheckeredPainter(
        rectSize: rectSize,
        color: color,
      ),
      child: child,
    );
  }
}

class CheckeredPainter extends CustomPainter {
  const CheckeredPainter({
    super.repaint,
    required this.rectSize,
    required this.color,
  });

  final double rectSize;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final yOffsets = List.generate(
      size.height ~/ rectSize + 1,
      (i) => i * rectSize,
    );
    final xOffsets = List.generate(
      size.width ~/ rectSize + 1,
      (i) => i * rectSize,
    );
    final path = Path();

    // Path coordinates are float32. Translating a row must give the same
    // corners as recording each square at its final position.
    const maxExactFloat32Integer = 1 << 24;
    if (rectSize > 0 &&
        rectSize == rectSize.truncateToDouble() &&
        size.longestSide + rectSize <= maxExactFloat32Integer) {
      final rows = [Path(), Path()];
      for (var column = 0; column < xOffsets.length; column++) {
        _addSquare(rows[column % 2], xOffsets[column], 0);
      }
      for (var row = 0; row < yOffsets.length; row++) {
        path.addPath(rows[row % 2], Offset(0, yOffsets[row]));
      }
    } else {
      for (final y in yOffsets) {
        for (final x in xOffsets) {
          if ((x ~/ rectSize).isOdd == (y ~/ rectSize).isOdd) {
            _addSquare(path, x, y);
          }
        }
      }
    }

    canvas.drawPath(path, Paint()..color = color);
  }

  void _addSquare(Path path, double x, double y) {
    path
      ..moveTo(x, y)
      ..lineTo(x + rectSize, y)
      ..lineTo(x + rectSize, y + rectSize)
      ..lineTo(x, y + rectSize)
      ..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
