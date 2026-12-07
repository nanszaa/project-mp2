import 'package:coffee_shop/features/coffee_order/domain/entities/voucher.dart';
import 'package:coffee_shop/features/coffee_order/presentation/pages/success_pages.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/qty_control.dart';
import 'package:flutter/material.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';

// [1. IMPORT ENTITAS, NOTIFIER, DAN HELPER FORMAT RUPIAH]
import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/utils/currency_formatter.dart';

class CartPages extends StatefulWidget {
  final CoffeeNotifier notifier;
  final String? token;
  final String? userId;
  final String? username;
  final String? member;

  const CartPages({
    super.key,
    required this.notifier,
    required this.token,
    required this.userId,
    required this.username,
    required this.member,
  });

  @override
  State<CartPages> createState() => _CartPagesState();
}

class _CartPagesState extends State<CartPages> {
  // Controller untuk membaca teks dari kotak Catatan ke Barista
  final TextEditingController _baristaNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Dengarkan setiap ada perubahan data keranjang pada CoffeeNotifier
    widget.notifier.addListener(_onCartStateChanged);
  }

  @override
  void dispose() {
    // Lepaskan listener dan controller untuk mencegah kebocoran memori
    widget.notifier.removeListener(_onCartStateChanged);
    _baristaNotesController.dispose();
    super.dispose();
  }

  // Fungsi sinkronisasi: Memperbarui tampilan saat item ditambah/dikurang/dihapus
  void _onCartStateChanged() {
    if (!mounted) return;
    setState(() {});
  }

  // ==============================================================
  // LOGIKA PENGELOMPOKAN MENU & KUANTITAS
  // ==============================================================

  // Menghitung berapa kali tiap menu dimasukkan ke dalam keranjang
  Map<String, int> _getItemQuantities() {
    final Map<String, int> quantities = {};
    for (var item in widget.notifier.cart) {
      quantities[item.id] = (quantities[item.id] ?? 0) + 1;
    }
    return quantities;
  }

  // Mengambil daftar menu unik tanpa duplikasi kartu
  List<CoffeeItem> _getUniqueCartItems() {
    final Map<String, CoffeeItem> uniqueMap = {};
    for (var item in widget.notifier.cart) {
      uniqueMap[item.id] = item;
    }
    return uniqueMap.values.toList();
  }

  // Menghapus seluruh porsi suatu menu dari keranjang (untuk tombol tanda silang 'x')
  void _deleteEntireItemFromCart(CoffeeItem item) {
    while (widget.notifier.cart.any((element) => element.id == item.id)) {
      widget.notifier.removeFromCart(
        widget.notifier.cart.firstWhere((element) => element.id == item.id),
      );
    }
  }

  bool get _isMember {
    final String? rawMember = widget.notifier.member ?? widget.member;
    if (rawMember == null) return false;
    final value = rawMember.trim().toLowerCase();
    return value.isNotEmpty && value != 'false';
  }

  @override
  Widget build(BuildContext context) {
    final uniqueItems = _getUniqueCartItems();
    final quantities = _getItemQuantities();
    final double subtotal = widget.notifier.totalPrice;
    final int totalMenuCount = widget.notifier.cart.length;
    final CoffeeNotifier notifier = widget.notifier;
    final double totalBayar = notifier.finalPrice;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: uniqueItems.isEmpty
            // Jika keranjang kosong, tampilkan layar Empty State
            ? _buildEmptyState()
            // Jika ada menu, tampilkan rincian pesanan
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),
                    const SizedBox(height: 16),
                    _buildCartHeader(totalMenuCount),
                    const SizedBox(height: 16),
                    ...uniqueItems.map((item) {
                      final qty = quantities[item.id] ?? 1;
                      return _buildCartItemCard(
                        item: item,
                        quantity: qty,
                        onDelete: () => _deleteEntireItemFromCart(item),
                        notifier: notifier,
                      );
                    }).toList(),
                    const SizedBox(height: 16),
                    _buildBaristaNotesBox(),
                    const SizedBox(height: 16),
                    _voucherSelector(notifier),
                    const SizedBox(height: 16),
                    _buildPaymentSummary(
                      subtotal,
                      totalBayar,
                      totalMenuCount,
                      notifier,
                    ),
                    const SizedBox(height: 16),
                    _paymentMethodSelector(notifier),
                    const SizedBox(height: 16),
                    _checkoutBtn(totalBayar, notifier),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surfaceBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 64,
                color: AppColors.primaryBrown,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Keranjangmu Masih Kosong',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Belum ada menu yang kamu pilih. Yuk, temukan aneka kopi dan roti lezat di menu!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textHint, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBrown,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Lihat Menu Kopi',
                style: TextStyle(color: AppColors.surfaceWhite),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceBg,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(width: 8),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kohi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  'Keranjang',
                  style: TextStyle(color: AppColors.textHint, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCartHeader(int totalItems) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Keranjang Pesanan',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.softCream,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '$totalItems Menu',
            style: const TextStyle(
              color: AppColors.primaryBrown,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCartItemCard({
    required CoffeeItem item,
    required int quantity,
    required VoidCallback onDelete,
    required CoffeeNotifier notifier,
  }) {
    final formattedPrice = formatRupiah(item.price);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: item.imageUrl.isNotEmpty
                ? Image.network(
                    item.imageUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 64,
                      height: 64,
                      color: AppColors.surfaceBg,
                      child: const Icon(
                        Icons.coffee,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : Container(
                    width: 64,
                    height: 64,
                    color: AppColors.surfaceBg,
                    child: const Icon(
                      Icons.coffee,
                      color: AppColors.textSecondary,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (item.category.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.category.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textHint,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  formattedPrice,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: onDelete,
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: AppColors.textHint,
                ),
              ),
              const SizedBox(height: 8),
              QtyControls(item: item, notifier: notifier),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBaristaNotesBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textHint.withValues(alpha: 0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Row(
                children: [
                  Text(
                    'Catatan ke Barista',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
              Text(
                'Opsional',
                style: TextStyle(color: Colors.grey, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _baristaNotesController,
            maxLines: 2,
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText:
                  'Contoh: Pisahkan gula untuk latte, croissant dipanaskan sedang...',
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 11),
              filled: true,
              fillColor: AppColors.scaffoldBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _voucherSelector(CoffeeNotifier notifier) {
    final List<Voucher> vouchers = notifier.availableVouchers;
    final Voucher? currentSelected = vouchers.contains(notifier.selectedVoucher)
        ? notifier.selectedVoucher
        : null;

    if (_isMember) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.textHint.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Voucher Member',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<Voucher?>(
              initialValue: currentSelected,
              isExpanded: true,
              decoration: InputDecoration(
                hintText: vouchers.isEmpty
                    ? 'Tidak ada voucher aktif saat ini'
                    : 'Pilih voucher...',
                hintStyle: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: 12,
                ),
                filled: true,
                fillColor: AppColors.surfaceWhite,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: [
                const DropdownMenuItem<Voucher?>(
                  value: null,
                  child: Text(
                    'Tidak menggunakan voucher',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                ...vouchers.map(
                  (voucher) => DropdownMenuItem<Voucher?>(
                    value: voucher,
                    child: Text(
                      '${voucher.code} (${formatRupiah(voucher.value)}%)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
              onChanged: (voucher) {
                notifier.selectVoucher(voucher);
              },
            ),
          ],
        ),
      );
    }
    // shrink scaffold
    return const SizedBox.shrink();
  }

  Widget _paymentMethodSelector(CoffeeNotifier notifier) {
    final List<String> methods = notifier.paymentMethods;
    final String? currentMethod =
        methods.contains(notifier.selectedPaymentMethod)
        ? notifier.selectedPaymentMethod
        : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textHint.withValues(alpha: 0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Metode Pembayaran',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            initialValue: currentMethod,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Pilih metode pembayaran...',
              hintStyle: const TextStyle(
                color: AppColors.textHint,
                fontSize: 12,
              ),
              filled: true,
              fillColor: AppColors.scaffoldBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: methods
                .map(
                  (method) => DropdownMenuItem<String?>(
                    value: method,
                    child: Row(
                      children: [
                        Icon(
                          _paymentIcon(method),
                          size: 16,
                          color: AppColors.primaryBrown,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          method,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
            onChanged: (method) {
              notifier.selectPaymentMethod(method);
            },
          ),
        ],
      ),
    );
  }

  IconData _paymentIcon(String method) {
    switch (method) {
      case 'GoPay':
      case 'DANA':
        return Icons.account_balance_wallet_outlined;
      case 'Bank Transfer':
        return Icons.account_balance_outlined;
      default:
        return Icons.payments_outlined;
    }
  }

  Widget _buildPaymentSummary(
    double subtotal,
    double totalBayar,
    int totalCount,
    CoffeeNotifier notifier,
  ) {
    final double discount = notifier.voucherDiscount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textHint.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Ringkasan Pembayaran',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal ($totalCount Item)',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                formatRupiah(subtotal),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (discount > 0 && notifier.selectedVoucher != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Diskon ${notifier.selectedVoucher?.code} (${notifier.selectedVoucher?.value}%)',
                  style: const TextStyle(fontSize: 12, color: Colors.green),
                ),
                Text(
                  '- ${formatRupiah(discount)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pajak & Layanan (10%)',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              Text(
                'Rp 0',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: AppColors.textHint),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Pembayaran',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Text(
                formatRupiah(totalBayar),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _checkoutBtn(double totalBayar, CoffeeNotifier notifier) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryBrown,
        foregroundColor: AppColors.surfaceWhite,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: notifier.isLoading
          ? null
          : () async {
              final notes = _baristaNotesController.text.trim();
              final bool success = await notifier.checkout(notes: notes);
              if (!context.mounted) return;

              if (success) {
                _baristaNotesController.clear();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SuccessPages(
                      notifier: widget.notifier,
                      token: widget.token,
                      userId: widget.userId,
                      username: widget.username,
                      member: widget.member,
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      notifier.errorMessage ?? 'Gagal membuat pesanan',
                    ),
                  ),
                );
              }
            },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primaryBrown,
          borderRadius: BorderRadius.circular(16),
        ),
        child: notifier.isLoading
            ? const Center(
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: AppColors.surfaceWhite,
                    strokeWidth: 2,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pesan Sekarang',
                    style: TextStyle(
                      color: AppColors.surfaceWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    formatRupiah(totalBayar),
                    style: const TextStyle(
                      color: AppColors.surfaceWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
