import 'package:coffee_shop/features/coffee_order/presentation/pages/home_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/menu_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/profile_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/scanner_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';

class BottomNavbar extends StatelessWidget {
  final int currentIndex;
  final CoffeeNotifier notifier;
  final String? token;
  final String? userId;
  final String? username;
  final String? member;
  final ValueChanged<int>? onTap;

  const BottomNavbar({
    super.key,
    required this.currentIndex,
    required this.notifier,
    this.token,
    this.userId,
    this.username,
    this.member,
    this.onTap,
  });

  void _onScanQrPressed(BuildContext context) {
    final effectiveToken = token ?? notifier.token;

    if (effectiveToken == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu untuk scan QR meja.'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScannerPages(notifier: notifier),
      ),
    );
  }

  void _handleNavigation(BuildContext context, int index) {
    if (onTap != null) {
      onTap!(index);
      return;
    }

    if (index == currentIndex) return;

    final effectiveToken = token ?? notifier.token;
    final effectiveUserId = userId ?? notifier.userId;
    final effectiveUsername = username ?? notifier.username;
    final effectiveMember = member ?? notifier.member;

    switch (index) {
      case 0:
        Navigator.popUntil(context, (route) => route.isFirst);
        break;

      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MenuScreen(
              notifier: notifier,
              token: effectiveToken,
              userId: effectiveUserId,
              username: effectiveUsername,
              member: effectiveMember,
            ),
          ),
        );
        break;

      case 2:
        _onScanQrPressed(context);
        break;

      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfilePages(
              notifier: notifier,
              token: effectiveToken,
              userId: effectiveUserId,
              username: effectiveUsername,
              member: effectiveMember,
            ),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.borderSubtle, width: 0.8),
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: AppColors.surfaceWhite,
        currentIndex: currentIndex,
        selectedItemColor: AppColors.primaryBrown,
        unselectedItemColor: AppColors.textHint,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 11,
        ),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => _handleNavigation(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.coffee_outlined),
            activeIcon: Icon(Icons.coffee),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_outlined),
            activeIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan QR',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}