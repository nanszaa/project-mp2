
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';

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
  String username = '';
  String email = '';
  String phone = '';

  bool isLoading = true;

  static const String phoneKey = 'profile_phone_number';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // Membaca data profil dari penyimpanan lokal.
  Future<void> loadProfile() async {
    try {
      final info = UserInfo();
      final prefs = await SharedPreferences.getInstance();

      final savedName = await info.getUsername();
      final savedEmail = await info.getToken();
      final savedPhone = prefs.getString(phoneKey);

      if (!mounted) return;

      setState(() {
        username = savedName ?? widget.username ?? '';
        email = savedEmail ?? widget.token ?? '';
        phone = savedPhone ?? '';
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Gagal membaca profil: $e');

      if (!mounted) return;

      setState(() {
        username = widget.username ?? '';
        email = widget.token ?? '';
        phone = '';
        isLoading = false;
      });
    }
  }

  // Membuka detail profil dan menerima perubahan.
  Future<void> openProfileDetail() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileDetailPages(
          username: username,
          email: email,
          phone: phone,
          isLoggedIn: widget.token != null,
          isMember: widget.member == 'true',
          tableStatus: widget.notifier.activeTable?.tableNumber ?? '-',
        ),
      ),
    );

    if (!mounted || result == null) return;

    final newName = result['name']?.toString() ?? username;
    final newEmail = result['email']?.toString() ?? email;
    final newPhone = result['phone']?.toString() ?? phone;

    // Simpan nomor telepon dan data terbaru.
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(phoneKey, newPhone);
    await UserInfo().setUsername(newName);
    await UserInfo().setToken(newEmail);

    if (!mounted) return;

    setState(() {
      username = newName;
      email = newEmail;
      phone = newPhone;
    });
  }

  void showInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.primaryBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(message),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Tutup',
              style: TextStyle(color: AppColors.primaryBrown),
            ),
          ),
        ],
      ),
    );
  }

  void showSecurityMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'Keamanan Akun & Notifikasi',
                style: TextStyle(
                  color: AppColors.primaryBrown,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline, color: AppColors.primaryBrown),
              title: const Text('Keamanan Akun'),
              subtitle: const Text('Kelola password akun'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                openProfileDetail();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.notifications_none,
                color: AppColors.primaryBrown,
              ),
              title: const Text('Notifikasi'),
              subtitle: const Text('Pengaturan pemberitahuan'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                showInfo(
                  'Notifikasi',
                  'Pengaturan notifikasi aplikasi.',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> confirmLogout() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBrown,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return;

    await UserInfo().logout();

    // Hapus nomor telepon lokal saat logout.
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(phoneKey);

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBg,
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            color: AppColors.primaryBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.surfaceWhite,
        foregroundColor: AppColors.primaryBrown,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBrown),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildProfileHeader(),
                  const SizedBox(height: 22),
                  buildShortcutCards(),
                  const SizedBox(height: 24),
                  buildSettingsMenu(),
                  const SizedBox(height: 20),
                  buildLogoutButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: AppColors.softCream,
            child: Icon(
              Icons.person,
              size: 48,
              color: AppColors.primaryBrown,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            username.isEmpty ? 'Pengguna' : username,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            email.isEmpty ? 'Email belum tersedia' : email,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textHint,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: AppColors.softCream,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.member == 'true' ? 'Member Kohi' : 'Pelanggan',
              style: const TextStyle(
                color: AppColors.primaryBrown,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildShortcutCards() {
    return Row(
      children: [
        Expanded(
          child: shortcutItem(
            Icons.receipt_long_outlined,
            'Riwayat Pesanan',
            'Lihat pesanan',
            () => showInfo(
              'Riwayat Pesanan',
              'Riwayat pesanan kamu.',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: shortcutItem(
            Icons.confirmation_number_outlined,
            'Voucher Saya',
            'Voucher tersedia',
            () => showInfo(
              'Voucher Saya',
              'Daftar voucher yang kamu miliki.',
            ),
          ),
        ),
      ],
    );
  }

  Widget shortcutItem(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 18,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.softCream,
              child: Icon(icon, color: AppColors.primaryBrown),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSettingsMenu() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          settingItem(
            Icons.person_outline,
            'Detail Profil',
            'Ubah nama, email, dan nomor telepon',
            openProfileDetail,
          ),
          divider(),
          settingItem(
            Icons.location_on_outlined,
            'Alamat & Meja Tersimpan',
            'Kelola alamat dan informasi meja',
            () => showInfo(
              'Alamat & Meja Tersimpan',
              'Informasi alamat dan meja tersimpan.',
            ),
          ),
          divider(),
          settingItem(
            Icons.receipt_outlined,
            'Riwayat Transaksi & Struk Digital',
            'Lihat transaksi dan bukti pembayaran',
            () => showInfo(
              'Riwayat Transaksi & Struk Digital',
              'Daftar transaksi dan struk digital.',
            ),
          ),
          divider(),
          settingItem(
            Icons.support_agent_outlined,
            'Pusat Bantuan Barista & FAQ',
            'Bantuan dan pertanyaan umum',
            () => showInfo(
              'Pusat Bantuan Barista & FAQ',
              'Informasi bantuan barista dan FAQ.',
            ),
          ),
          divider(),
          settingItem(
            Icons.security_outlined,
            'Keamanan Akun & Notifikasi',
            'Kelola password dan notifikasi',
            showSecurityMenu,
          ),
        ],
      ),
    );
  }

  Widget divider() {
    return const Divider(
      height: 1,
      indent: 70,
      endIndent: 16,
      color: Color(0xFFECE8E2),
    );
  }

  Widget settingItem(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 7,
      ),
      leading: CircleAvatar(
        backgroundColor: AppColors.softCream,
        child: Icon(icon, color: AppColors.primaryBrown),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textHint,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.textHint,
      ),
      onTap: onTap,
    );
  }

  Widget buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: confirmLogout,
        icon: const Icon(Icons.logout),
        label: const Text(
          'Keluar dari Akun',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.redAccent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
