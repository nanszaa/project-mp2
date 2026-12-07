import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/order.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/auth_background.dart';
import 'package:flutter/material.dart';

class SuccessPages extends StatelessWidget {
  final CoffeeNotifier notifier;
  final String? token;
  final String? userId;
  final String? username;
  final String? member;

  const SuccessPages({
    super.key,
    required this.notifier,
    required this.token,
    required this.userId,
    required this.username,
    required this.member,
  });

  String _formatOrderNumber(Order? order) {
    final rawId = order?.id?.trim() ?? '';
    if (rawId.isEmpty) return '-';
    return rawId.startsWith('#') ? rawId : '#$rawId';
  }

  String _formatItemsSummary(Order? order) {
    final List<CoffeeItem> sourceItems =
        (order != null && order.items.isNotEmpty) ? order.items : notifier.cart;

    if (sourceItems.isEmpty) {
      return 'Es kopi susu aren, Flat white';
    }

    // Menggabungkan nama menu beserta jumlahnya jika > 1
    final Map<String, int> counts = {};
    for (final item in sourceItems) {
      counts[item.name] = (counts[item.name] ?? 0) + 1;
    }

    return counts.entries
        .map((e) => e.value > 1 ? '${e.key} (${e.value}x)' : e.key)
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final Order? order = notifier.currentOrder;
    final String orderNumberText = _formatOrderNumber(order);
    final String itemsSummaryText = _formatItemsSummary(order);

    return AuthBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryBrown,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.surfaceWhite,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Pesanan berhasil dibuat',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBrown,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Pesanan kamu akan siap dalam 10 menit.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Order $orderNumberText',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBrown,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      itemsSummaryText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBrown,
                    foregroundColor: AppColors.surfaceWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke menu',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckmarkRipple() {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryBrown, width: 1.2),
            ),
          ),
          Container(
            width: 176,
            height: 176,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryBrown, width: 1.2),
            ),
          ),
          Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryBrown, width: 1.2),
            ),
          ),
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentOrange,
            ),
          ),
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryBrown,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.surfaceWhite,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }
}
