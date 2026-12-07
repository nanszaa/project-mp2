
import 'package:flutter/material.dart';
import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/application/services/profile_service.dart';

class EditProfilePages extends StatefulWidget {
  final String username;
  final String email;
  final String phone;

  const EditProfilePages({
    super.key,
    required this.username,
    required this.email,
    required this.phone,
  });

  @override
  State<EditProfilePages> createState() => _EditProfilePagesState();
}

class _EditProfilePagesState extends State<EditProfilePages> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.username);
    emailController = TextEditingController(text: widget.email);
    phoneController = TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    if (isSaving || !formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final userId = await UserInfo().getUserID();

      if (userId == null || userId.toString().isEmpty) {
        throw Exception('ID pengguna tidak ditemukan. Silakan login kembali.');
      }

      final name = nameController.text.trim();
      final email = emailController.text.trim();
      final phone = phoneController.text.trim();

      final success = await ProfileService().updateProfile(
        userId: userId.toString(),
        name: name,
        email: email,
        phone: phone,
      );

      if (!success) {
        throw Exception('Profil gagal disimpan.');
      }

      await UserInfo().setUsername(name);
      await UserInfo().setToken(email);

      if (!mounted) return;

      Navigator.pop(context, {
        'name': name,
        'email': email,
        'phone': phone,
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan profil: $e')),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        actions: [
          IconButton(
            tooltip: 'Simpan',
            onPressed: isSaving ? null : saveProfile,
            icon: isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check, size: 28),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 45,
                  child: Icon(Icons.person, size: 48),
                ),
              ),
              const SizedBox(height: 28),
              const Text('Nama Lengkap'),
              const SizedBox(height: 8),
              TextFormField(
                controller: nameController,
                decoration: inputDecoration(
                  'Masukkan nama lengkap',
                  Icons.person_outline,
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nama tidak boleh kosong'
                        : null,
              ),
              const SizedBox(height: 20),
              const Text('Email'),
              const SizedBox(height: 8),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: inputDecoration(
                  'Masukkan email',
                  Icons.email_outlined,
                ),
                validator: (value) {
                  if (value == null ||
                      !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                          .hasMatch(value.trim())) {
                    return 'Masukkan email yang valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text('Nomor Telepon'),
              const SizedBox(height: 8),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: inputDecoration(
                  'Masukkan nomor telepon',
                  Icons.phone_outlined,
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nomor telepon tidak boleh kosong'
                        : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveProfile,
                  icon: const Icon(Icons.save),
                  label: Text(
                    isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
