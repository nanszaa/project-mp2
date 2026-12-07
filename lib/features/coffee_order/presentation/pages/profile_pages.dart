
import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/profile_detail_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/login_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/order_history_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/bottom_navbar.dart';
import 'package:flutter/material.dart';

class ProfilePages extends StatefulWidget {
  final CoffeeNotifier notifier;
  final String? token;
  final String? userId;
  final String? username;
  final String? member;

  const ProfilePages({
    super.key,
    required this.notifier,
    this.token,
    this.userId,
    this.username,
    this.member,
  });

  @override
  State<ProfilePages> createState() => _ProfilePagesState();
}

class _ProfilePagesState extends State<ProfilePages> {
  String _email = '';
  String _phone = '';

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    await widget.notifier.loadSession(
      initialToken: widget.token,
      initialUserId: widget.userId,
      initialUsername: widget.username,
      initialMember: widget.member,
    );
  }

  String _fallbackEmail(String username) {
    return '${username.toLowerCase().replaceAll(' ', '')}@email.com';
  }

  Future<void> _openDetail() async {
    final notifier = widget.notifier;
    final table = notifier.activeTable;
    final username = notifier.username ?? 'Tamu Kohi';

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileDetailPages(
          username: username,
          email: _email.isNotEmpty
              ? _email
              : _fallbackEmail(username),
          phone: _phone,
          isLoggedIn: notifier.token?.trim().isNotEmpty == true,
          isMember: notifier.isMember,
          tableStatus: table != null
              ? 'Terkoneksi Meja ${table.tableNumber} • Dine-in'
              : 'Belum Terhubung Meja',
        ),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _email = result['email']?.toString() ?? _email;
        _phone = result['phone']?.toString() ?? _phone;
      });
    }

    await notifier.loadSession();
  }

  Future<void> _handleLogout() async {
    try {
      await UserInfo().logout();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LoginPages(
            notifier: widget.notifier,
            username: '',
            token: '',
            userId: '',
            member: '',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal logout: $e'),
        ),
      );
    }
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
            final isLoggedIn =
                notifier.token?.trim().isNotEmpty == true;

            final isMember = notifier.isMember;
            final displayName = notifier.username ?? 'Tamu Kohi';
            final activeTable = notifier.activeTable;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(context, activeTable),
                  const SizedBox(height: 16),

                  _buildUserProfileHeader(
                    context,
                    displayName,
                    isLoggedIn,
                    activeTable,
                    isMember,
                  ),
                  const SizedBox(height: 16),

                  _buildShortcutCards(context),
                  const SizedBox(height: 16),

                  _buildSettingsSection(context),
                  const SizedBox(height: 20),

                  _buildLogoutButton(context, notifier),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavbar(
        currentIndex: 3,
        notifier: notifier,
        token: widget.token ?? notifier.token,
        userId: widget.userId ?? notifier.userId,
        username: widget.username ?? notifier.username,
        member: widget.member ?? notifier.member,
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, dynamic activeTable) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: AppColors.circleButtonBg,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Kohi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUserProfileHeader(
    BuildContext context,
    String username,
    bool isLoggedIn,
    dynamic activeTable,
    bool isMember,
  ) {
    return Row(
      children: [
        Container(
          width: 65,
          height: 65,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.imagePlaceholder,
          ),
          child: const Icon(
            Icons.person,
            size: 35,
            color: AppColors.textHint,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      username,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (isLoggedIn && isMember)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softCream,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Member',
                        style: TextStyle(
                          color: AppColors.primaryBrown,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                isLoggedIn
                    ? (_email.isNotEmpty
                        ? _email
                        : _fallbackEmail(username))
                    : 'Belum Login',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: activeTable != null
                          ? Colors.green
                          : Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      activeTable != null
                          ? 'Terkoneksi Meja ${activeTable.tableNumber} • Dine-in'
                          : 'Belum Terhubung Meja',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: activeTable != null
                            ? Colors.green
                            : Colors.orange[800],
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (isLoggedIn)
          InkWell(
            onTap: _openDetail,
            customBorder: const CircleBorder(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.circleButtonBg,
              ),
              child: const Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildShortcutCards(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _shortcutItem(
            Icons.receipt_long,
            'Riwayat Pesanan',
            '14 Order',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrderHistoryPages(
                  notifier: widget.notifier,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _shortcutItem(
            Icons.local_activity_outlined,
            'Voucher Saya',
            '3 Aktif',
            hasBadge: true,
          ),
        ),
      ],
    );
  }

  Widget _shortcutItem(
    IconData icon,
    String title,
    String subtitle, {
    bool hasBadge = false,
    VoidCallback? onTap,
  }) {
    final card = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                size: 20,
                color: AppColors.primaryBrown,
              ),
              if (hasBadge)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.accentOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '3',
                    style: TextStyle(
                      color: AppColors.surfaceWhite,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: card,
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              'PENGATURAN & BANTUAN',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.textHint,
                letterSpacing: 0.5,
              ),
            ),
          ),
          _settingItem(
            Icons.location_on_outlined,
            'Alamat & Meja Tersimpan',
            'Kohi Senopati • Meja Favorit',
          ),
          _settingItem(
            Icons.lock_outline,
            'Keamanan Akun & Notifikasi',
            'Biometrik, PIN Transaksi & Promo',
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _settingItem(
    IconData icon,
    String title,
    String subtitle, {
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surfaceBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ),
            title: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.textHint,
            ),
            onTap: () {},
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            color: AppColors.borderSubtle,
            indent: 60,
            endIndent: 16,
          ),
      ],
    );
  }

  Widget _buildLogoutButton(
    BuildContext context,
    CoffeeNotifier notifier,
  ) {
    return InkWell(
      onTap: _handleLogout,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.logout,
              size: 18,
              color: Colors.redAccent,
            ),
            SizedBox(width: 8),
            Text(
              'Keluar dari Akun',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
