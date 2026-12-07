import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';

class KohiLogo extends StatelessWidget {
  final double size;
  final bool showSubtitle;

  const KohiLogo({
    super.key,
    this.size = 28,
    this.showSubtitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Objek Logo Kohi
        Container(
          width: size * 1.3,
          height: size * 1.3,
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite, // Soft cream hangat
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryBrown, // Primary Brown
              width: 1.5,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Garis lengkung uap / aroma kopi estetik di atas
              Positioned(
                top: size * 0.22,
                child: CustomPaint(
                  painter: _SteamPainter(),
                  size: Size(size * 0.5, size * 0.3),
                ),
              ),
              // Badan cangkir / wadah kopi minimalis
              Positioned(
                bottom: size * 0.28,
                child: Container(
                  width: size * 0.55,
                  height: size * 0.35,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBrown,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Teks Kohi yang menyatu dengan sub-teks natural
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Kohi',
              style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                height: 1.0,
                letterSpacing: -0.6,
              ),
            ),
            if (showSubtitle) ...[
              const SizedBox(height: 3),
              const Text(
                'Artisan Coffee',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// Custom Painter untuk uap kopi yang organik dan elegan
class _SteamPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryBrown
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Kurva uap 1
    path.moveTo(size.width * 0.3, size.height);
    path.quadraticBezierTo(
      size.width * 0.1,
      size.height * 0.5,
      size.width * 0.4,
      0,
    );

    // Kurva uap 2
    final path2 = Path();
    path2.moveTo(size.width * 0.7, size.height);
    path2.quadraticBezierTo(
      size.width * 0.9,
      size.height * 0.5,
      size.width * 0.6,
      0,
    );

    canvas.drawPath(path, paint);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}