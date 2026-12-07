import 'package:coffee_shop/features/coffee_order/application/services/order_service.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/order.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/presentation/utils/currency_formatter.dart';
import 'package:coffee_shop/features/coffee_order/presentation/utils/order_lines.dart';
import 'package:coffee_shop/features/coffee_order/presentation/utils/order_status.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Riwayat pesanan user yang sedang login, diambil langsung dari API.
/// Halaman detail pesanan (_OrderDetailPage) sudah digabung di file ini,
/// jadi tidak perlu file order_detail_pages.dart.
class OrderHistoryPages extends StatefulWidget {
  final CoffeeNotifier notifier;

  const OrderHistoryPages({super.key, required this.notifier});

  @override
  State<OrderHistoryPages> createState() => _OrderHistoryPagesState();
}

class _OrderHistoryPagesState extends State<OrderHistoryPages> {
  final OrderService _service = OrderService();

  bool _isLoading = true; // spinner penuh hanya untuk muat awal / coba lagi
  String? _error;
  List<Order> _orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final userId = widget.notifier.userId ?? '';

    if (userId.isEmpty) {
      if (!mounted) return;
      setState(() {
        _orders = [];
        _error = 'Silakan login terlebih dahulu.';
        _isLoading = false;
      });
      return;
    }

    try {
      final orders = await _service.fetchOrdersByUser(userId);
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _error = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      final hadData = _orders.isNotEmpty;
      setState(() {
        _isLoading = false;
        if (!hadData) _error = 'Gagal memuat riwayat pesanan.\n$message';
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
    await _loadOrders();
  }

  Future<void> _openDetail(Order order) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _OrderDetailPage(order: order)),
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
        title: const Text('Riwayat Pesanan'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryBrown),
              )
            : RefreshIndicator(
                color: AppColors.primaryBrown,
                onRefresh: _loadOrders,
                child: _error != null
                    ? _buildError(_error!)
                    : _orders.isEmpty
                        ? _buildEmpty()
                        : _buildList(),
              ),
      ),
    );
  }

  // ListView agar tarik-untuk-muat-ulang tetap bisa dipakai.
  Widget _buildEmpty() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 120),
        Icon(Icons.receipt_long, size: 56, color: AppColors.textHint),
        SizedBox(height: 12),
        Center(
          child: Text(
            'Belum ada riwayat pesanan',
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
            'Pesanan yang sudah kamu buat akan muncul di sini.',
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
      itemCount: _orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final order = _orders[i];
        return _OrderCard(order: order, onTap: () => _openDetail(order));
      },
    );
  }
}

// ============================================================
// KARTU PESANAN (daftar riwayat)
// ============================================================
class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  @override
  Widget build(BuildContext context) {
    final lines = groupOrderItems(order.items);
    final status = orderStatusLabel(order.orderStatus);
    final statusColor = orderStatusColor(status);
    final hasId = order.id != null && order.id!.isNotEmpty;

    return Material(
      color: AppColors.surfaceWhite,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      hasId ? 'Pesanan #${order.id}' : 'Pesanan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _dateFormat.format(order.timestamp.toLocal()),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const Divider(height: 20, color: AppColors.borderSubtle),
              if (lines.isEmpty)
                const Text(
                  'Rincian item tidak tersedia',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary),
                )
              else
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${line.qty}x  ${line.name}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          formatRupiah(line.subtotal),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              if (order.notes.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Catatan: ${order.notes}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const Divider(height: 20, color: AppColors.borderSubtle),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.metode.isEmpty ? 'Total' : 'Total • ${order.metode}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    // totalPrice dari API sudah termasuk potongan voucher.
                    formatRupiah(order.totalPrice),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HALAMAN DETAIL PESANAN
// ============================================================
class _OrderDetailPage extends StatelessWidget {
  final Order order;

  const _OrderDetailPage({required this.order});

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy, HH:mm');

  @override
  Widget build(BuildContext context) {
    final lines = groupOrderItems(order.items);
    final status = orderStatusLabel(order.orderStatus);
    final statusColor = orderStatusColor(status);
    final hasId = order.id != null && order.id!.isNotEmpty;
    final double subtotal = lines.fold<double>(0, (s, l) => s + l.subtotal);
    // Selisih subtotal item dan total bayar = potongan (mis. voucher member).
    final double discount =
        subtotal > order.totalPrice ? subtotal - order.totalPrice : 0;
    final String tableText =
        (order.tableId == null || order.tableId!.isEmpty) ? '-' : order.tableId!;

    return Scaffold(
      backgroundColor: AppColors.surfaceBg,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text(hasId ? 'Pesanan #${order.id}' : 'Detail Pesanan'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _card(
              child: Column(
                children: [
                  _row(
                    'Status',
                    valueWidget: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  _row(
                    'Waktu',
                    value: _dateFormat.format(order.timestamp.toLocal()),
                  ),
                  _row('Meja', value: tableText),
                  _row(
                    'Metode Bayar',
                    value: order.metode.isEmpty ? '-' : order.metode,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rincian Pesanan',
                    style: AppTypography.sectionTitle,
                  ),
                  const SizedBox(height: 12),
                  if (lines.isEmpty)
                    const Text(
                      'Rincian item tidak tersedia',
                      style: AppTypography.bodySmall,
                    )
                  else
                    for (final l in lines)
                      _row(
                        '${l.qty}x  ${l.name}',
                        value: formatRupiah(l.subtotal),
                      ),
                  const Divider(height: 24, color: AppColors.borderSubtle),
                  if (discount > 0) ...[
                    _row('Subtotal', value: formatRupiah(subtotal)),
                    _row('Potongan', value: '- ${formatRupiah(discount)}'),
                  ],
                  _row(
                    'Total Bayar',
                    value: formatRupiah(order.totalPrice),
                    bold: true,
                  ),
                ],
              ),
            ),
            if (order.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Catatan', style: AppTypography.sectionTitle),
                    const SizedBox(height: 8),
                    Text(order.notes, style: AppTypography.bodySmall),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: child,
      );

  Widget _row(
    String label, {
    String? value,
    Widget? valueWidget,
    bool bold = false,
  }) {
    final style = TextStyle(
      fontSize: bold ? 14 : 12.5,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: bold ? AppColors.textPrimary : AppColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          valueWidget ??
              Text(
                value ?? '',
                style: style.copyWith(color: AppColors.textPrimary),
              ),
        ],
      ),
    );
  }
}