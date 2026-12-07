import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';

/// Satu baris rincian: menu yang sama (id + harga) digabung jadi qty.
class OrderLine {
  final String name;
  final double price;
  int qty;

  OrderLine({required this.name, required this.price, this.qty = 0});

  double get subtotal => price * qty;
}

/// Item pesanan tersimpan satu per satu, jadi dikelompokkan per menu.
/// Kunci memakai id (fallback nama) + harga agar varian tidak tertimpa.
List<OrderLine> groupOrderItems(List<CoffeeItem> items) {
  final Map<String, OrderLine> lines = {};
  for (final item in items) {
    final key = '${item.id.isNotEmpty ? item.id : item.name}|${item.price}';
    final line =
        lines.putIfAbsent(key, () => OrderLine(name: item.name, price: item.price));
    line.qty += 1;
  }
  return lines.values.toList();
}