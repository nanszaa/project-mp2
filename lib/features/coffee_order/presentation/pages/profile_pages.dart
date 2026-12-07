import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/login_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';
import 'profile_detail_pages.dart';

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
            final isMember = notifier.isMember;
            final displayName = notifier.username ?? 'Tamu Kohi';
            final activeTable = notifier.activeTable;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER
                  _buildTopBar(context, activeTable),

                  const SizedBox(height: 16),

                  // PROFIL PENGGUNA
                  _buildUserProfileHeader(
                    context,
                    displayName,
                    isLoggedIn,
                    activeTable,
                    isMember,
                  ),

                  const SizedBox(height: 16),

                  // RIWAYAT DAN VOUCHER
                  _buildShortcutCards(context),

                  const SizedBox(height: 16),

                  // PENGATURAN DAN BANTUAN
                  _buildSettingsSection(context),

                  const SizedBox(height: 20),

                  // LOGOUT
                  _buildLogoutButton(context, notifier),

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildTopBar(BuildContext context, dynamic activeTable) {
    return Row(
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
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'Kohi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // PROFILE HEADER
  // ==========================================

  
Widget _buildUserProfileHeader(
  BuildContext context,
  String username,
  bool isLoggedIn,
  dynamic activeTable,
  bool isMember,
) {
  return InkWell(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProfileDetailPages(
            username: username,
            isLoggedIn: isLoggedIn,
            isMember: isMember,
            tableStatus: activeTable != null
                ? 'Meja ${activeTable.tableNumber}'
                : 'Belum terhubung meja',
          ),
        ),
      );
    },
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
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
                        style: TextStyle(
                          color: activeTable != null
                              ? Colors.green
                              : Colors.orange,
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
          const Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: AppColors.textHint,
          ),
        ],
      ),
    ),
  );
}

  // ==========================================
  // SHORTCUT RIWAYAT DAN VOUCHER
  // ==========================================

  Widget _buildShortcutCards(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _shortcutItem(
            Icons.receipt_long,
            'Riwayat Pesanan',
            '14 Order',
            onTap: () {
              _showFeatureDialog(
                context,
                'Riwayat Pesanan',
                'Daftar pesanan yang pernah kamu lakukan.',
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _shortcutItem(
            Icons.local_activity_outlined,
            'Voucher Saya',
            '3 Aktif',
            hasBadge: true,
            onTap: () {
              _showFeatureDialog(
                context,
                'Voucher Saya',
                'Daftar voucher yang tersedia untuk akun kamu.',
              );
            },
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
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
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
        ),
      ),
    );
  }

  // ==========================================
  // PENGATURAN DAN BANTUAN
  // ==========================================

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
            onTap: () {
              _showFeatureDialog(
                context,
                'Alamat & Meja Tersimpan',
                'Kelola alamat dan meja favorit kamu.',
              );
            },
          ),

          _settingItem(
            Icons.receipt_outlined,
            'Riwayat Transaksi & Struk Digital',
            'Unduh e-receipt dan pajak pesanan',
            onTap: () {
              _showFeatureDialog(
                context,
                'Riwayat Transaksi & Struk Digital',
                'Lihat riwayat transaksi dan struk digital kamu.',
              );
            },
          ),

          _settingItem(
            Icons.headset_mic_outlined,
            'Pusat Bantuan Barista & FAQ',
            'Tanya seputar seduhan atau kendala akun',
            onTap: () {
              _showFeatureDialog(
                context,
                'Pusat Bantuan Barista & FAQ',
                'Temukan bantuan dan jawaban atas pertanyaan kamu.',
              );
            },
          ),

          _settingItem(
            Icons.lock_outline,
            'Keamanan Akun & Notifikasi',
            'Biometrik, PIN Transaksi & Promo',
            showDivider: false,
            onTap: () {
              _showFeatureDialog(
                context,
                'Keamanan Akun & Notifikasi',
                'Atur keamanan akun dan notifikasi aplikasi.',
              );
            },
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
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: ListTile(
            onTap: onTap,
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

  // ==========================================
  // DIALOG FITUR
  // ==========================================

  void _showFeatureDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontSize: 16,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Tutup',
                style: TextStyle(
                  color: AppColors.primaryBrown,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // LOGOUT
  // ==========================================

  Widget _buildLogoutButton(BuildContext context, CoffeeNotifier notifier) {
    return InkWell(
      onTap: () {
        _showLogoutConfirmation(context, notifier);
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

  void _showLogoutConfirmation(BuildContext context, CoffeeNotifier notifier) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Keluar dari Akun?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun Kohi?',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                UserInfo().logout();

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginPages(
                      notifier: notifier,
                      username: '',
                      token: '',
                      userId: '',
                      member: '',
                    ),
                  ),
                );
              },
              child: const Text(
                'Ya, Keluar',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
