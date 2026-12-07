
import 'package:flutter/material.dart';
import 'edit_profile_pages.dart';

class ProfileDetailPages extends StatefulWidget {
  final String username;
  final bool isLoggedIn;
  final bool isMember;
  final String tableStatus;

  const ProfileDetailPages({
    super.key,
    required this.username,
    required this.isLoggedIn,
    required this.isMember,
    required this.tableStatus,
  });

  @override
  State<ProfileDetailPages> createState() =>
      _ProfileDetailPagesState();
}

class _ProfileDetailPagesState
    extends State<ProfileDetailPages> {
  late String username;

  @override
  void initState() {
    super.initState();
    username = widget.username;
  }

  Future<void> _openEditProfile() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return EditProfilePages(
            username: username,
          );
        },
      ),
    );

    if (!mounted) return;

    if (result != null && result.isNotEmpty) {
      setState(() {
        username = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F0),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F5F0),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Profil',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const SizedBox(height: 20),

            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFE8DED1),
              child: Icon(
                Icons.person,
                size: 55,
                color: Colors.brown,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              username,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              widget.isMember
                  ? 'Member Kohi'
                  : 'Pelanggan Kohi',
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 30),

            _infoItem(
              Icons.person_outline,
              'Nama Pengguna',
              username,
            ),

            _infoItem(
              Icons.email_outlined,
              'Email',
              'Belum tersedia',
            ),

            _infoItem(
              Icons.card_membership,
              'Status Member',
              widget.isMember ? 'Member' : 'Non Member',
            ),

            _infoItem(
              Icons.table_restaurant,
              'Meja Aktif',
              widget.tableStatus,
            ),

            _infoItem(
              Icons.verified_user_outlined,
              'Status Akun',
              widget.isLoggedIn ? 'Sudah Login' : 'Tamu',
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton.icon(
                onPressed: _openEditProfile,
                icon: const Icon(Icons.edit),
                label: const Text(
                  'Edit Profil',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
            color: Colors.brown,
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
