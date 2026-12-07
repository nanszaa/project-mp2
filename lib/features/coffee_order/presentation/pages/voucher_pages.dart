import 'package:coffee_shop/features/coffee_order/application/services/voucher_service.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/voucher.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Halaman "Voucher Saya": daftar voucher aktif dari API.
/// Ketuk kartu voucher untuk melihat detail & menyalin kode.
class VoucherPages extends StatefulWidget {
  final CoffeeNotifier notifier;

  const VoucherPages({super.key, required this.notifier});

  @override
  State<VoucherPages> createState() => _VoucherPagesState();
}

class _VoucherPagesState extends State<VoucherPages> {
  final VoucherService _service = VoucherService();

  bool _isLoading = true;
  String? _error;
  List<Voucher> _vouchers = [];

  bool get _isMember => widget.notifier.isMember;

  // Voucher khusus member terkunci bila user bukan member.
  bool _isLocked(Voucher v) => v.memberOnly && !_isMember;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final all = await _service.fetchVouchers();

      // Hanya yang aktif; yang bisa dipakai tampil lebih dulu.
      final active = all.where((v) => v.isActive).toList()
        ..sort((a, b) {
          final la = _isLocked(a) ? 1 : 0;
          final lb = _isLocked(b) ? 1 : 0;
          return la.compareTo(lb);
        });

      if (!mounted) return;
      setState(() {
        _vouchers = active;
        _error = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      final hadData = _vouchers.isNotEmpty;
      setState(() {
        _isLoading = false;
        if (!hadData) _error = 'Gagal memuat voucher.\n$message';
      });
      if (hadData) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyegarkan data: $message')),
        );
      }
    }
  }

  Future<void> _retry() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    await _load();
  }

  String _percent(Voucher v) {
    final n = v.value % 1 == 0 ? v.value.toInt().toString() : v.value.toString();
    return '$n%';
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kode $code disalin'),
        backgroundColor: AppColors.primaryBrown,
      ),
    );
  }

  void _showDetail(Voucher v) {
    final locked = _isLocked(v);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceWhite,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _badge(_percent(v), locked),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        v.title.isEmpty ? 'Voucher ${v.code}' : v.title,
                        style: AppTypography.sectionTitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (v.description.trim().isNotEmpty)
                  Text(v.description, style: AppTypography.bodySmall),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.softCream,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          v.code,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            color: AppColors.primaryBrown,
                          ),
                        ),
                      ),
                      Text(
                        'Diskon ${_percent(v)}',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (v.memberOnly) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        locked ? Icons.lock_outline : Icons.verified_outlined,
                        size: 16,
                        color: locked ? Colors.redAccent : AppColors.primaryBrown,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          locked
                              ? 'Khusus member. Daftar sebagai member untuk memakai voucher ini.'
                              : 'Khusus member. Kamu berhak memakai voucher ini.',
                          style: TextStyle(
                            fontSize: 12,
                            color: locked
                                ? Colors.redAccent
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                const Text(
                  'Pilih voucher ini di halaman keranjang saat checkout.',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: locked
                        ? null
                        : () async {
                            Navigator.pop(sheetContext);
                            await _copyCode(v.code);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBrown,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.copy, size: 18),
                    label: Text(locked ? 'Khusus Member' : 'Salin Kode'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBg,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: const Text('Voucher Saya'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryBrown),
              )
            : RefreshIndicator(
                color: AppColors.primaryBrown,
                onRefresh: _load,
                child: _error != null
                    ? _buildError(_error!)
                    : _vouchers.isEmpty
                        ? _buildEmpty()
                        : _buildList(),
              ),
      ),
    );
  }

  Widget _buildEmpty() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 120),
        Icon(Icons.confirmation_number_outlined,
            size: 56, color: AppColors.textHint),
        SizedBox(height: 12),
        Center(
          child: Text(
            'Belum ada voucher aktif',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(height: 4),
        Center(
          child: Text(
            'Voucher yang tersedia akan muncul di sini.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildError(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        const SizedBox(height: 120),
        const Icon(Icons.error_outline, size: 56, color: AppColors.textHint),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton(
            onPressed: _retry,
            child: const Text('Coba lagi'),
          ),
        ),
      ],
    );
  }

  Widget _buildList() {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: _vouchers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _voucherCard(_vouchers[i]),
    );
  }

  Widget _badge(String text, bool locked) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: locked ? AppColors.circleButtonBg : AppColors.softCream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: locked ? AppColors.textHint : AppColors.primaryBrown,
        ),
      ),
    );
  }

  Widget _voucherCard(Voucher v) {
    final locked = _isLocked(v);

    return Material(
      color: AppColors.surfaceWhite,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      child: InkWell(
        onTap: () => _showDetail(v),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _badge(_percent(v), locked),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      v.title.isEmpty ? 'Voucher ${v.code}' : v.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: locked
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (v.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        v.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.borderSubtle),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            v.code,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        if (v.memberOnly) ...[
                          const SizedBox(width: 6),
                          Icon(
                            locked ? Icons.lock_outline : Icons.verified_outlined,
                            size: 14,
                            color: locked
                                ? AppColors.textHint
                                : AppColors.primaryBrown,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'Member',
                            style: TextStyle(
                              fontSize: 11,
                              color: locked
                                  ? AppColors.textHint
                                  : AppColors.primaryBrown,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}