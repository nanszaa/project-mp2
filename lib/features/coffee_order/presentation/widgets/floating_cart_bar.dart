import 'package:coffee_shop/features/coffee_order/presentation/pages/cart_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';
// Sesuaikan import CartPages dan CoffeeNotifier dengan struktur folder proyekmu
// import 'package:coffee_shop/features/coffee_order/presentation/pages/cart_pages.dart';
// import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';

class FloatingCartBar extends StatelessWidget {
  final CoffeeNotifier notifier;
  final String? token;
  final String? userId;
  final String? username;
  final dynamic member;
  final double bottomOffset;
  final bool uniqueItemNames;

  const FloatingCartBar({
    super.key,
    required this.notifier,
    this.token,
    this.userId,
    this.username,
    this.member,
    this.bottomOffset = 12,
    this.uniqueItemNames = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        final cartItems = notifier.cart;
        final int totalItems = cartItems.length;
        final double totalPrice = notifier.totalPrice;

        if (totalItems < 1) {
          return const SizedBox.shrink();
        }

        final String selectedMenuNames = cartItems
        .map((item) => item.name.toString())
        .toSet()
        .join(', ');

        return Positioned(
          left: 16,
          right: 16,
          bottom: bottomOffset,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            color: AppColors.primaryBrown,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CartPages(
                      notifier: notifier,
                      token: token,
                      userId: userId,
                      username: username,
                      member: member,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // Jumlah item (atas) & daftar nama menu (bawah)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$totalItems item',
                            style: const TextStyle(
                              color: AppColors.surfaceWhite,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selectedMenuNames,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.surfaceWhite.withOpacity(0.85),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Total harga & ikon keranjang
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Rp ${totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.surfaceWhite,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.surfaceWhite,
                          size: 24,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}