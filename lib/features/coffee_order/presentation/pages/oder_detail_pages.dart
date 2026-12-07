import 'package:coffee_shop/features/coffee_order/domain/entities/order.dart';
import 'package:coffee_shop/features/coffee_order/presentation/utils/currency_formatter.dart';
import 'package:coffee_shop/features/coffee_order/presentation/utils/order_lines.dart';
import 'package:coffee_shop/features/coffee_order/presentation/utils/order_status.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Detail satu pesanan (data dari API, dikirim dari halaman riwayat).
class OrderDetailPages extends StatelessWidget {
  final Order order;

  const OrderDetailPages({super.key, required this.order});

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy, HH:mm');

  @override
  Widget build(BuildContext context) {
    final lines = groupOrderItems(order.items);
    final status = orderStatusLabel(order.orderStatus);
    final statusColor = orderStatusColor(status);
    final hasId = order.id != null && order.id!.isNotEmpty;
    final subtotal = lines.fold<double>(0, (s, l) => s + l.subtotal);
    // Selisih subtotal item dan total bayar = potongan (mis. voucher member).
    final discount = (subtotal - order.totalPrice).clamp(0, double.infinity);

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
                          horizontal: 10, vertical: 4),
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
                  _row('Waktu', value: _dateFormat.format(order.timestamp.toLocal())),
                  _row('Meja',
                      value: (order.tableId == null || order.tableId!.isEmpty)
                          ? '-'
                          : order.tableId!),
                  _row('Metode Bayar',
                      value: order.metode.isEmpty ? '-' : order.metode),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rincian Pesanan', style: AppTypography.sectionTitle),
                  const SizedBox(height: 12),
                  if (lines.isEmpty)
                    const Text('Rincian item tidak tersedia',
                        style: AppTypography.bodySmall)
                  else
                    for (final l in lines)
                      _row('${l.qty}x  ${l.name}', value: formatRupiah(l.subtotal)),
                  const Divider(height: 24, color: AppColors.borderSubtle),
                  if (discount > 0) ...[
                    _row('Subtotal', value: formatRupiah(subtotal)),
                    _row('Potongan', value: '- ${formatRupiah(discount)}'),
                  ],
                  _row('Total Bayar',
                      value: formatRupiah(order.totalPrice), bold: true),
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

  Widget _row(String label,
      {String? value, Widget? valueWidget, bool bold = false}) {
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