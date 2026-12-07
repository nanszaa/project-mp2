
import 'package:flutter/material.dart';
import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/application/services/profile_service.dart';

class ChangePasswordPages extends StatefulWidget {
  const ChangePasswordPages({super.key});

  @override
  State<ChangePasswordPages> createState() =>
      _ChangePasswordPagesState();
}

class _ChangePasswordPagesState extends State<ChangePasswordPages> {
  final formKey = GlobalKey<FormState>();
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isSaving = false;
  bool hideOld = true;
  bool hideNew = true;
  bool hideConfirm = true;

  @override
  void dispose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> savePassword() async {
    if (isSaving || !formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final userId = await UserInfo().getUserID();

      if (userId == null || userId.toString().isEmpty) {
        throw Exception('ID pengguna tidak ditemukan.');
      }

      final success = await ProfileService().changePassword(
        userId: userId.toString(),
        oldPassword: oldPasswordController.text,
        newPassword: newPasswordController.text,
      );

      if (!success) {
        throw Exception('Password gagal diperbarui.');
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password berhasil diperbarui.')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengganti password: $e')),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ganti Password'),
        actions: [
          IconButton(
            tooltip: 'Simpan Password',
            onPressed: isSaving ? null : savePassword,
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
              const Text('Password Lama'),
              const SizedBox(height: 8),
              TextFormField(
                controller: oldPasswordController,
                obscureText: hideOld,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hideOld ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => hideOld = !hideOld),
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty
                        ? 'Password lama harus diisi'
                        : null,
              ),
              const SizedBox(height: 20),
              const Text('Password Baru'),
              const SizedBox(height: 8),
              TextFormField(
                controller: newPasswordController,
                obscureText: hideNew,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hideNew ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => hideNew = !hideNew),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return 'Password minimal 6 karakter';
                  }
                  if (value == oldPasswordController.text) {
                    return 'Password baru harus berbeda';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text('Konfirmasi Password Baru'),
              const SizedBox(height: 8),
              TextFormField(
                controller: confirmPasswordController,
                obscureText: hideConfirm,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock_reset),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hideConfirm
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => hideConfirm = !hideConfirm),
                  ),
                ),
                validator: (value) =>
                    value != newPasswordController.text
                        ? 'Konfirmasi password tidak sama'
                        : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : savePassword,
                  icon: const Icon(Icons.save),
                  label: Text(
                    isSaving ? 'Menyimpan...' : 'Simpan Password',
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
