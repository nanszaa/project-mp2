import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class QtyControls extends StatelessWidget {
  final CoffeeItem item; // Ganti menjadi CoffeeItem sesuai tipe model menu kamu
  final CoffeeNotifier notifier; // Ganti menjadi CoffeeNotifier
  final VoidCallback? onAdded;

  const QtyControls({
    super.key,
    required this.item,
    required this.notifier,
    this.onAdded,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        final int qty = notifier.cart
            .where((cartItem) => cartItem.id == item.id)
            .length;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (qty >= 1) ...[
              InkWell(
                onTap: () => notifier.removeFromCart(item),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: const Icon(
                    Icons.remove,
                    size: 14,
                    color: AppColors.primaryBrown,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '$qty',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
            InkWell(
              onTap: () {
                notifier.addToCart(item);
                onAdded?.call();
              },
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.primaryBrown,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.add,
                  size: 14,
                  color: AppColors.surfaceWhite,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}