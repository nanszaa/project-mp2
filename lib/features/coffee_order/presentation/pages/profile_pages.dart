import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/login_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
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
  @override
  void initState() {
    super.initState();
    widget.notifier.loadSession(
      initialToken: widget.token,
      initialUserId: widget.userId,
      initialUsername: widget.username,
      initialMember: widget.member,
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
            final isLoggedIn = notifier.token != null;
            final displayName = notifier.username ?? 'Tamu Kohi';
            final activeTable = notifier.activeTable;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Top Bar / Header
                  _buildTopBar(context, activeTable),
                  const SizedBox(height: 16),

                  // 2. User Profile Card Info
                  _buildUserProfileHeader(displayName, isLoggedIn, activeTable),
                  const SizedBox(height: 16),

                  // 3. Kohi Fellowship Membership Card
                  _buildMembershipCard(context, isLoggedIn, notifier),
                  const SizedBox(height: 16),

                  // 4. Three Shortcut Cards (Riwayat, Voucher, Metode Bayar)
                  _buildShortcutCards(context),
                  const SizedBox(height: 16),

                  // 5. Default Coffee Recipe Preferences
                  _buildDefaultRecipeSection(context),
                  const SizedBox(height: 16),

                  // 6. Settings & Support List
                  _buildSettingsSection(context),
                  const SizedBox(height: 20),

                  // 7. Logout Button
                  _buildLogoutButton(context, notifier),
                  const SizedBox(height: 16),

                  // 8. App Version Footer
                  _buildAppVersionFooter(),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, dynamic activeTable) {
    final tableText = activeTable != null
        ? 'Meja ${activeTable.tableNumber} • Dine-in'
        : 'Belum Scan Meja';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kohi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  tableText,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.circleButtonBg,
              ),
              child: const Icon(
                Icons.search,
                size: 20,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.circleButtonBg,
              ),
              child: const Icon(
                Icons.notifications_none,
                size: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUserProfileHeader(
      String username, bool isLoggedIn, dynamic activeTable) {
    return Row(
      children: [
        Container(
          width: 65,
          height: 65,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.imagePlaceholder,
          ),
          child: const Icon(Icons.person, size: 35, color: AppColors.textHint),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    username,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (isLoggedIn)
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
                        'Gold',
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
                    ? '${username.toLowerCase().replaceAll(' ', '')}@email.com'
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
                      color: activeTable != null ? Colors.green : Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    activeTable != null
                        ? 'Terkoneksi Meja ${activeTable.tableNumber} • Dine-in'
                        : 'Belum Terhubung Meja',
                    style: TextStyle(
                      color: activeTable != null
                          ? Colors.green
                          : Colors.orange[800],
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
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
      ],
    );
  }

  Widget _buildMembershipCard(
      BuildContext context, bool isLoggedIn, CoffeeNotifier notifier) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KOHI FELLOWSHIP',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Kohi Gold Member',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Icon(Icons.card_membership, color: Colors.white30, size: 36),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Total Saldo Poin',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 2),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '350',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 4),
              Text(
                'Kohi Pts',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress ke Platinum',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                '350 / 500 Pts',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: 350 / 500,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.softCream),
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tersisa 150 poin lagi untuk nikmati complimentary pour-over bulanan.',
            style: TextStyle(color: Colors.white60, fontSize: 11),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isLoggedIn && notifier.userId != null
                    ? 'ID: KH-${notifier.userId}-GLD'
                    : 'ID: KH-GUEST-GLD',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Fitur Tukar Poin belum tersedia.'),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.local_offer_outlined,
                  size: 14,
                  color: AppColors.primaryBrown,
                ),
                label: const Text(
                  'Tukar Poin',
                  style: TextStyle(
                    color: AppColors.primaryBrown,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.softCream,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ],
      ),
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
        const SizedBox(width: 8),
        Expanded(
          child: _shortcutItem(
            Icons.account_balance_wallet_outlined,
            'Metode Bayar',
            'QRIS / GoPay',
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
  }) {
    return Container(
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
              Icon(icon, size: 20, color: AppColors.primaryBrown),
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
  }

  Widget _buildDefaultRecipeSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            children: const [
              Row(
                children: [
                  Icon(Icons.tune, size: 16, color: AppColors.textPrimary),
                  SizedBox(width: 6),
                  Text(
                    'Racikan Default Saya',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                'Atur',
                style: TextStyle(
                  color: AppColors.primaryBrown,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Kohi Barista akan otomatis merekomendasikan takaran favoritmu saat order:',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _recipeChip('☕ Oat Milk (Oatside)'),
              _recipeChip('💧 Less Sugar (50%)'),
              _recipeChip('❄️ Normal Ice'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recipeChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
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
            Icons.receipt_outlined,
            'Riwayat Transaksi & Struk Digital',
            'Unduh e-receipt dan pajak pesanan',
          ),
          _settingItem(
            Icons.headset_mic_outlined,
            'Pusat Bantuan Barista & FAQ',
            'Tanya seputar seduhan atau kendala akun',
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
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.textPrimary),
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

  Widget _buildLogoutButton(BuildContext context, CoffeeNotifier notifier) {
    return InkWell(
      onTap: () {
        UserInfo().logout();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPages(notifier: notifier,username: '', token: '', userId: '', member: '',)));
      },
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
            Icon(Icons.logout, size: 18, color: Colors.redAccent),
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

  Widget _buildAppVersionFooter() {
    return const Center(
      child: Text(
        'Kohi Coffee App v2.4.0 (104) • Dibuat dengan cinta untuk penikmat kopi',
        style: TextStyle(color: AppColors.textHint, fontSize: 10),
        textAlign: TextAlign.center,
      ),
    );
  }
}