import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/menu_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/profile_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/scanner_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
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

  @override
  void initState() {
    super.initState();
    widget.notifier.loadSession(
      initialToken: widget.token,
      initialUserId: widget.userId,
      initialUsername: widget.username,
      initialMember: widget.member,
    );
    widget.notifier.loadMenu();
    widget.notifier.loadVouchers();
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
      backgroundColor: AppColors.surfaceBg,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: notifier,
          builder: (context, _) {
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopHeader(notifier.token, notifier.username),
                      const SizedBox(height: 20),
                      _buildGreetingSection(notifier),
                      const SizedBox(height: 16),
                      _buildScanQrBanner(notifier),
                      const SizedBox(height: 20),
                      _buildMemberPromoCard(notifier),
                      const SizedBox(height: 20),
                      _buildMenuList(notifier),
                      const SizedBox(height: 20),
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

  Widget _buildTopHeader(String? token, String? username) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Row(
          children: [
            Icon(Icons.coffee, color: AppColors.primaryBrown, size: 16),
            SizedBox(width: 8),
            Text(
              'KopiKita',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBrown,
              ),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfilePages(
                  notifier: widget.notifier,
                  token: token,
                  userId: widget.notifier.userId,
                  username: username,
                  member: widget.notifier.member,
                ),
              ),
            );
          },
          label: Text(
            token != null ? (username ?? 'Member') : 'Login',
            style: const TextStyle(
              color: AppColors.primaryBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
          icon: Icon(
            token != null ? Icons.person : Icons.login,
            size: 16,
            color: AppColors.primaryBrown,
          ),
        ),
      ],
    );
  }

  Widget _buildGreetingSection(CoffeeNotifier notifier) {
    final bool hasTable = notifier.activeTable != null;
    final tableName =
        notifier.activeTable?.tableNumber ?? notifier.activeTable?.id ?? '';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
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
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Scan QR di meja untuk pesan & diantar langsung.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: hasTable ? const Color(0xFFE6F4EA) : AppColors.softCream,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasTable ? Icons.check_circle : Icons.table_restaurant,
                size: 14,
                color: hasTable ? Colors.green[800] : AppColors.primaryBrown,
              ),
              const SizedBox(width: 6),
              Text(
                hasTable ? 'Meja $tableName' : 'Belum Scan Meja',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBrown,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasTable
                ? 'Terhubung ke Meja ${notifier.activeTable!.tableNumber}'
                : 'Pesan dari Meja via Scan QR',
            style: const TextStyle(
              color: AppColors.surfaceWhite,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            notifier.token != null
                ? 'Arahkan kamera ke QR code pada meja kosong, pilih menu, lalu bayar.'
                : 'Login dulu ke aplikasi, lalu scan QR meja agar pesanan langsung diantar ke mejamu.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _onScanQrPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.softCream,
              foregroundColor: AppColors.primaryBrown,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.qr_code_scanner, size: 18),
            label: Text(
              hasTable ? 'Ganti / Scan Ulang QR' : 'Scan QR Meja',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberPromoCard(CoffeeNotifier notifier) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_offer,
            color: AppColors.primaryBrown,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notifier.token != null
                      ? 'Promo Khusus Member Aktif'
                      : 'Info Promo Member',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Member dapat menikmati promo spesial, termasuk saat transaksi lewat kasir atau web.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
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
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.textPrimary,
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
                foregroundColor: AppColors.accentOrange,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lihat Menu',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        previewMenus.isEmpty
            ? const Text(
                'Belum ada menu tersedia.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: previewMenus
                      .map((item) => _buildMenuCarouselCard(item))
                      .toList(),
                ),
              ),
      ],
    );
  }

  Widget _buildMenuCarouselCard(CoffeeItem item) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1 / 1,
            child: item.imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      topRight: Radius.circular(14),
                    ),
                    child: Image.network(
                      item.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: AppColors.imagePlaceholder,
                        child: const Icon(
                          Icons.coffee,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  )
                : Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: AppColors.imagePlaceholder,
                    child: const Icon(
                      Icons.coffee,
                      color: AppColors.textHint,
                    ),
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description.toString(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Rp ${item.price}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.accentOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    QtyControls(item: item, notifier: widget.notifier),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaiterAssistanceCard(CoffeeNotifier notifier) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 32, 8, 32),
      child: Text(
        notifier.activeTable != null
            ? 'Setelah pembayaran berhasil, barista menyiapkan pesanan dan waiter/kasir akan mengantarnya ke Meja ${notifier.activeTable!.tableNumber}.'
            : 'Pesanan QR akan langsung diantar waiter/kasir ke meja setelah selesai dibuat. Butuh bantuan? Hubungi kasir atau waiter.',
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildBottomNavBar(int currentIndex) {
    return BottomNavigationBar(
      backgroundColor: AppColors.surfaceWhite,
      currentIndex: currentIndex,
      selectedItemColor: AppColors.primaryBrown,
      unselectedItemColor: AppColors.textHint,
      onTap: (index) {
        if (index == 1) {
          _onScanQrPressed();
          return;
        }
        setState(() {
          _selectedNavIndex = index;
        });
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.qr_code_scanner),
          label: 'Scan QR',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'Pesanan',
        ),
      ],
    );
  }
}