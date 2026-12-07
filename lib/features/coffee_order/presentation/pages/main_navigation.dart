import 'package:coffee_shop/features/coffee_order/presentation/pages/home_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/menu_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/profile_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/scanner_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:flutter/material.dart';

class MainNavigation extends StatefulWidget {
  final CoffeeNotifier notifier;
  final String? token;
  final String? userId;
  final String? username;
  final String? member;

  const MainNavigation({
    super.key,
    required this.notifier,
    this.token,
    this.userId,
    this.username,
    this.member,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePages(
        notifier: widget.notifier,
        token: widget.token,
        userId: widget.userId,
        username: widget.username,
        member: widget.member,
      ),
      MenuScreen(
        notifier: widget.notifier,
        token: widget.token,
        userId: widget.userId,
        username: widget.username,
        member: widget.member,
      ),
      ProfilePages(
        notifier: widget.notifier,
        token: widget.token,
        userId: widget.userId,
        username: widget.username,
        member: widget.member,
      ),
    ];
  }

  void _onScanQrPressed() {
    if (widget.notifier.token == null) {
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
        builder: (context) => ScannerPages(notifier: widget.notifier),
      ),
    );
  }

  // Getter untuk menerjemahkan index halaman (IndexedStack) ke index BottomNavigationBar
  int get _navBarIndex {
    if (_currentIndex == 2) {
      return 3; // Jika halaman aktif adalah Profile (index 2 di _pages), maka navBar menunjuk ke index 3
    }
    return _currentIndex; // Home (0) dan Menu (1) posisinya sama
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFD5CFC7), width: 0.8)),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          currentIndex: _navBarIndex, // Menggunakan getter agar sinkron dengan 4 item
          selectedItemColor: const Color(0xFF6F4523),
          unselectedItemColor: const Color(0xFF756E68),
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
          onTap: (index) {
            // Jika menekan tombol Scan QR (index ke-2 di BottomNavigationBar)
            if (index == 2) {
              _onScanQrPressed();
              return; 
            }

            // Mapping index BottomNavigationBar kembali ke index _pages (IndexedStack)
            // 0 -> Home (0)
            // 1 -> Menu (1)
            // 3 -> Profile (2)
            int pageIndex = index > 2 ? index - 1 : index;

            setState(() {
              _currentIndex = pageIndex;
            });
          },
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
      ),
    );
  }
}