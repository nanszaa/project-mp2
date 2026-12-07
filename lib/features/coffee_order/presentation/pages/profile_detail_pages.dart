
import 'package:flutter/material.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/application/services/profile_service.dart';

import 'edit_profile_pages.dart';
import 'change_password_pages.dart';

class ProfileDetailPages extends StatefulWidget {
  final String username;
  final String email;
  final String phone;
  final bool isLoggedIn;
  final bool isMember;
  final String tableStatus;

  const ProfileDetailPages({
    super.key,
    required this.username,
    required this.email,
    required this.phone,
    required this.isLoggedIn,
    required this.isMember,
    required this.tableStatus,
  });

  @override
  State<ProfileDetailPages> createState() => _ProfileDetailPagesState();
}

class _ProfileDetailPagesState extends State<ProfileDetailPages> {
  late String username;
  late String email;
  late String phone;

  bool isLoadingProfile = false;

  @override
  void initState() {
    super.initState();

    username = widget.username;
    email = widget.email;
    phone = widget.phone;

    loadProfileFromKaylabs();
  }

  // Mengambil data profil terbaru dari Kaylabs.
  Future<void> loadProfileFromKaylabs() async {
    if (!mounted) return;

    setState(() {
      isLoadingProfile = true;
    });

    try {
      final userId = await UserInfo().getUserID();

      if (userId == null || userId.toString().isEmpty) {
        return;
      }

      final profile = await ProfileService().getProfile(userId.toString());

      if (profile != null && mounted) {
        setState(() {
          username = profile['name']?.toString() ?? username;
          email = profile['email']?.toString() ?? email;

          final phoneFromApi =
              profile['phone_number'] ?? profile['phone'];

          if (phoneFromApi != null &&
              phoneFromApi.toString().trim().isNotEmpty) {
            phone = phoneFromApi.toString();
          }
        });
      }
    } catch (e) {
      debugPrint('Gagal mengambil profil dari Kaylabs: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingProfile = false;
        });
      }
    }
  }

  // Data yang dikirim kembali ke halaman Profil Saya.
  Map<String, dynamic> get profileResult {
    return {
      'name': username,
      'email': email,
      'phone': phone,
    };
  }

  // Tombol kembali.
  void backToProfile() {
    Navigator.pop<Map<String, dynamic>>(
      context,
      profileResult,
    );
  }

  Future<void> openEditProfile() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePages(
          username: username,
          email: email,
          phone: phone,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        username = result['name']?.toString() ?? username;
        email = result['email']?.toString() ?? email;
        phone = result['phone']?.toString() ?? phone;
      });
    }
  }

  Future<void> openChangePassword() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ChangePasswordPages(),
      ),
    );
  }

  Widget detailItem(String title, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
      ),
      subtitle: Text(
        value.trim().isEmpty ? '-' : value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Map<String, dynamic>>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          backToProfile();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail Profil'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: backToProfile,
          ),
          actions: [
            if (isLoadingProfile)
              const Padding(
                padding: EdgeInsets.only(right: 16),
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 12),
            const Center(
              child: CircleAvatar(
                radius: 45,
                child: Icon(Icons.person, size: 48),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                username,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  detailItem(
                    'Nama Lengkap',
                    username,
                    Icons.person_outline,
                  ),
                  const Divider(height: 1),
                  detailItem(
                    'Email',
                    email,
                    Icons.email_outlined,
                  ),
                  const Divider(height: 1),
                  detailItem(
                    'Nomor Telepon',
                    phone,
                    Icons.phone_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Edit Profil'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openEditProfile,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('Ganti Password'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openChangePassword,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
