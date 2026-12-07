import 'package:material_ui/material_ui.dart';

class SignalMark extends StatelessWidget {
  const SignalMark({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(26),
    painter: _SignalPainter(Theme.of(context).colorScheme.primary),
  );
}

class _SignalPainter extends CustomPainter {
  const _SignalPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 28, size.height / 28);
    final rails = Path()
      ..moveTo(5, 7)
      ..lineTo(13, 7)
      ..cubicTo(17, 7, 17, 14, 21, 14)
      ..moveTo(5, 14)
      ..lineTo(23, 14)
      ..moveTo(5, 21)
      ..lineTo(13, 21)
      ..cubicTo(17, 21, 17, 14, 21, 14);
    canvas.drawPath(
      rails,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(24, 14), 3, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SignalPainter oldDelegate) => oldDelegate.color != color;
}
