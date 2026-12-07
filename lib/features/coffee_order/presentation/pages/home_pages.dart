import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/voucher.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/menu_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/profile_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/scanner_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/kohi_logo.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/floating_cart_bar.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/menu_detail.dart';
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

  // Menampilkan detail menu
  void _showDetail(BuildContext context) {}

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
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopHeader(),
                      const SizedBox(height: 16),

                      _buildGreetingSection(notifier),
                      const SizedBox(height: 20),

                      _buildScanQrBanner(notifier),
                      const SizedBox(height: 20),

                      _buildVoucherSection(notifier),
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
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Scan QR di meja untuk pesan & diantar langsung.',
                style: TextStyle(fontSize: 13, color: AppColors.textHint),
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
              color: hasTable
                  ? Colors.green.withValues(alpha: 0.3)
                  : AppColors.borderSubtle,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasTable ? Icons.check_circle : Icons.table_restaurant,
                size: 13,
                color: hasTable ? Colors.green[800] : AppColors.primaryBrown,
              ),
              const SizedBox(width: 5),
              Text(
                hasTable ? 'Meja $tableName' : 'Belum Scan',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: hasTable ? Colors.green[900] : AppColors.textPrimary,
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
        color: AppColors.primaryBrown,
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
              color: AppColors.surfaceWhite,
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
                foregroundColor: AppColors.primaryBrown,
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

  // VOUCHER SECTION

  Widget _buildVoucherSection(CoffeeNotifier notifier) {
    final List<Voucher> voucherList = notifier.availableVouchers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Voucher Spesial',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EAE1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${voucherList.length} Voucher',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.primaryBrown,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (voucherList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  size: 38,
                  color: Colors.brown.shade300,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Belum Ada Voucher',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Voucher menarik akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textHint),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 190,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: voucherList.length,
              itemBuilder: (context, index) {
                return _buildVoucherCard(voucherList[index]);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildVoucherCard(Voucher voucher) {
    final String discount = voucher.value % 1 == 0
        ? voucher.value.toStringAsFixed(0)
        : voucher.value.toString();

    return Container(
      width: 285,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6F4523), Color(0xFF432916)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBrown.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -25,
            child: Icon(
              Icons.local_offer,
              size: 120,
              color: Colors.white.withOpacity(0.07),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.confirmation_number,
                          color: Color(0xFFE7C99B),
                          size: 17,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'KOHÍ SPECIAL VOUCHER',
                          style: TextStyle(
                            color: Color(0xFFE7C99B),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    if (voucher.memberOnly)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7C99B),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'MEMBER',
                          style: TextStyle(
                            color: Color(0xFF432916),
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$discount%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 3, left: 6),
                      child: Text(
                        'OFF',
                        style: TextStyle(
                          color: Color(0xFFE7C99B),
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  voucher.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Expanded(
                  child: Text(
                    voucher.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFE5DFD5),
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 14,
                      color: Color(0xFFE7C99B),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Kode:',
                      style: TextStyle(color: Color(0xFFE5DFD5), fontSize: 11),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        voucher.code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFE7C99B),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // MENU SECTION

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
                color: AppColors.textPrimary,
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
                foregroundColor: AppColors.primaryBrown,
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
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Belum ada menu tersedia.',
                  style: TextStyle(fontSize: 13, color: AppColors.textHint),
                ),
              )
            : SizedBox(
                height: 200,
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
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (context) {
              return MenuDetail(item: item);
            },
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: item.imageUrl.isNotEmpty
                    ? Image.network(
                        item.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFF0EAE1),
                            child: const Icon(
                              Icons.coffee,
                              color: AppColors.textHint,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: const Color(0xFFF0EAE1),
                        child: const Icon(
                          Icons.coffee,
                          color: AppColors.textHint,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Rp ${item.price}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryBrown,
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
      ),
    );
  }

  Widget _buildWaiterAssistanceCard(CoffeeNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        notifier.activeTable != null
            ? 'Pesanan akan diantar langsung oleh waiter ke Meja ${notifier.activeTable!.tableNumber}.'
            : 'Pesan dari meja via scan QR agar langsung diantar oleh waiter. Jika ada kendala, silakan hubungi waiter untuk bantuan.',
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textHint,
          height: 1.4,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  // BOTTOM NAVIGATION

  Widget _buildBottomNavBar(int currentIndex) {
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
