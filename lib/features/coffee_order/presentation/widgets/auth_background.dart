import 'package:flutter/material.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6), // Warm off-white background
      body: Stack(
        children: [
          // Dekorasi Lingkaran & Titik-titik (Custom Painter)
          Positioned.fill(
            child: CustomPaint(
              painter: _AuthDecorPainter(),
            ),
          ),
          // Konten Utama Halaman
          SafeArea(
            child: child,
          ),
        ],
      ),
    );
  }
}

class _AuthDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = const Color(0xFFE5DFD5).withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final fillCirclePaint = Paint()
      ..color = const Color(0xFFF0EAE1).withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // 1. Lingkaran Konsentris Pojok Kanan Atas
    final topRightCenter = Offset(size.width * 0.88, size.height * 0.08);
    canvas.drawCircle(topRightCenter, 45, fillCirclePaint);
    canvas.drawCircle(topRightCenter, 65, ringPaint);
    canvas.drawCircle(topRightCenter, 90, ringPaint);
    canvas.drawCircle(topRightCenter, 115, ringPaint);

    // 2. Lingkaran Konsentris Pojok Kiri Bawah
    final bottomLeftCenter = Offset(size.width * 0.05, size.height * 0.94);
    canvas.drawCircle(bottomLeftCenter, 45, ringPaint);
    canvas.drawCircle(bottomLeftCenter, 70, ringPaint);
    canvas.drawCircle(bottomLeftCenter, 95, ringPaint);

    // 3. Pola Titik-titik (Dot Matrix) di area belakang judul
    final dotPaint = Paint()
      ..color = const Color(0xFFD6CEC2).withOpacity(0.7)
      ..style = PaintingStyle.fill;

    const double startX = 32.0;
    const double startY = 145.0;
    const double spacing = 14.0;

    for (int row = 0; row < 5; row++) {
      for (int col = 0; col < 8; col++) {
        canvas.drawCircle(
          Offset(startX + (col * spacing), startY + (row * spacing)),
          1.5,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}