import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/menu_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/profile_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/scanner_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/kohi_logo.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/floating_cart_bar.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/qty_control.dart';
import 'package:flutter/material.dart';

class HomePages extends StatefulWidget {
  final CoffeeNotifier notifier;
  final String? token;
  final String? userId;
  final String? username;
  final String? member;

  const HomePages({
    super.key,
    required this.notifier,
    this.token,
    this.userId,
    this.username,
    this.member,
  });

  @override
  _HomePagesState createState() => _HomePagesState();
}

class _HomePagesState extends State<HomePages> {
  int _selectedNavIndex = 0;

  // Palet Warna Konsisten Estetik
  static const Color primaryBrown = Color(0xFF6F4523);
  static const Color surfaceBg = Color(0xFFFAF9F6);
  static const Color surfaceWhite = Colors.white;
  static const Color textDark = Color(0xFF1E1B18);
  static const Color textMuted = Color(0xFF756E68);
  static const Color borderLight = Color(0xFFD5CFC7);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.notifier.loadSession(
        initialToken: widget.token,
        initialUserId: widget.userId,
        initialUsername: widget.username,
        initialMember: widget.member,
      );
      widget.notifier.loadMenu();
      widget.notifier.loadVouchers();
    });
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

  @override
  Widget build(BuildContext context) {
    final notifier = widget.notifier;

    return Scaffold(
      backgroundColor: surfaceBg,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: notifier,
          builder: (context, _) {
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopHeader(),
                      const SizedBox(height: 16),
                      _buildGreetingSection(notifier),
                      const SizedBox(height: 20),
                      _buildScanQrBanner(notifier),
                      const SizedBox(height: 16),
                      _buildMemberPromoCard(notifier),
                      const SizedBox(height: 24),
                      _buildMenuList(notifier),
                      const SizedBox(height: 24),
                      _buildWaiterAssistanceCard(notifier),
                    ],
                  ),
                ),
                FloatingCartBar(
                  notifier: notifier,
                  token: notifier.token,
                  userId: notifier.userId,
                  username: notifier.username,
                  member: notifier.member,
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(_selectedNavIndex),
    );
  }

  Widget _buildTopHeader() {
    return const KohiLogo(size: 26, showSubtitle: true);
  }

  Widget _buildGreetingSection(CoffeeNotifier notifier) {
    final bool hasTable = notifier.activeTable != null;
    final tableName =
        notifier.activeTable?.tableNumber ?? notifier.activeTable?.id ?? '';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notifier.token != null && notifier.username != null
                    ? 'Halo, ${notifier.username}!'
                    : 'Selamat Datang!',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Scan QR di meja untuk pesan & diantar langsung.',
                style: TextStyle(fontSize: 13, color: textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: hasTable ? const Color(0xFFE6F4EA) : const Color(0xFFF0EAE1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasTable ? Colors.green.withOpacity(0.3) : borderLight,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasTable ? Icons.check_circle : Icons.table_restaurant,
                size: 13,
                color: hasTable ? Colors.green[800] : primaryBrown,
              ),
              const SizedBox(width: 5),
              Text(
                hasTable ? 'Meja $tableName' : 'Belum Scan',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: hasTable ? Colors.green[900] : textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScanQrBanner(CoffeeNotifier notifier) {
    final bool hasTable = notifier.activeTable != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryBrown,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasTable
                ? 'Terhubung ke Meja ${notifier.activeTable!.tableNumber}'
                : 'Pesan dari Meja via Scan QR',
            style: const TextStyle(
              color: surfaceWhite,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            notifier.token != null
                ? 'Arahkan kamera ke QR code pada meja kosong, pilih menu, lalu bayar.'
                : 'Login dulu ke aplikasi, lalu scan QR meja agar pesanan langsung diantar ke meja.',
            style: const TextStyle(
              color: Color(0xFFE5DFD5),
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ElevatedButton.icon(
              onPressed: _onScanQrPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF7F4F0),
                foregroundColor: primaryBrown,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.qr_code_scanner, size: 16),
              label: Text(
                hasTable ? 'Ganti / Scan Ulang QR' : 'Scan QR Meja',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberPromoCard(CoffeeNotifier notifier) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderLight, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F4F0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              color: primaryBrown,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notifier.token != null
                      ? 'Promo Khusus Member Aktif'
                      : 'Info Promo Member',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Nikmati promo spesial member untuk setiap transaksi langsung maupun via aplikasi.',
                  style: TextStyle(
                    fontSize: 12,
                    color: textMuted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuList(CoffeeNotifier notifier) {
    final allMenus = notifier.menuList;
    final previewMenus = allMenus.take(10).toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Jelajahi Menu',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: textDark,
                letterSpacing: -0.3,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MenuScreen(
                      notifier: widget.notifier,
                      token: widget.token,
                      userId: widget.userId,
                      username: widget.username,
                      member: widget.member,
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: primaryBrown,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lihat Semua',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 15),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        previewMenus.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Text(
                  'Belum ada menu tersedia.',
                  style: TextStyle(fontSize: 13, color: textMuted),
                ),
              )
            : SizedBox(
                height: 236,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: previewMenus.length,
                  itemBuilder: (context, index) {
                    return _buildMenuCarouselCard(previewMenus[index]);
                  },
                ),
              ),
      ],
    );
  }

  Widget _buildMenuCarouselCard(CoffeeItem item) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderLight, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: SizedBox(
              height: 110,
              width: double.infinity,
              child: item.imageUrl.isNotEmpty
                  ? Image.network(
                      item.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFFF0EAE1),
                        child: const Icon(Icons.coffee, color: textMuted),
                      ),
                    )
                  : Container(
                      color: const Color(0xFFF0EAE1),
                      child: const Icon(Icons.coffee, color: textMuted),
                    ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Rp ${item.price}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: primaryBrown,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: QtyControls(item: item, notifier: widget.notifier),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaiterAssistanceCard(CoffeeNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        notifier.activeTable != null
            ? 'Pesanan akan diantar langsung oleh waiter ke Meja ${notifier.activeTable!.tableNumber}.'
            : 'Pesan dari meja via scan QR agar langsung diantar oleh waiter. Jika ada kendala, silakan hubungi waiter untuk bantuan.',
        style: const TextStyle(fontSize: 12, color: textMuted, height: 1.4),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildBottomNavBar(int currentIndex) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: borderLight, width: 0.8)),
      ),
      child: BottomNavigationBar(
        backgroundColor: surfaceWhite,
        currentIndex: currentIndex,
        selectedItemColor: primaryBrown,
        unselectedItemColor: textMuted,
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
          if (index == 1) {
            _onScanQrPressed();
            return;
          }
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfilePages(
                  notifier: widget.notifier,
                  token: widget.token,
                  userId: widget.userId,
                  username: widget.username,
                  member: widget.member,
                ),
              ),
            );
            return;
          }
          setState(() {
            _selectedNavIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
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
