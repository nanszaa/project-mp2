import 'package:flutter/material.dart';
import 'package:coffee_shop/features/coffee_order/presentation/widgets/qty_control.dart';
import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/presentation/utils/currency_formatter.dart';

// Deskripsi untuk setiap menu kopi
String getMenuDescription(String name) {
  switch (name.trim().toLowerCase()) {
    case 'dirty matcha latte':
      return 'Perpaduan matcha premium dengan susu segar dan espresso yang menghasilkan kombinasi rasa earthy khas matcha, tekstur creamy, serta sentuhan pahit kopi yang nikmat.';

    case 'pandan palm sugar latte':
      return 'Perpaduan espresso, susu segar, aroma pandan yang harum, dan manis alami gula aren. Menghadirkan cita rasa kopi yang lembut dengan sentuhan tradisional Indonesia.';

    case 'sparkling citrus coffee':
      return 'Kombinasi espresso dengan soda berkarbonasi dan kesegaran citrus yang memberikan sensasi rasa segar, sedikit asam, serta sentuhan pahit kopi yang unik.';

    case 'salted caramel oat macchiato':
      return 'Perpaduan espresso, susu oat yang lembut, dan saus salted caramel dengan sentuhan rasa gurih serta manis yang seimbang. Cocok untuk pencinta kopi dengan cita rasa creamy.';

    case 'vietnamese egg coffee':
      return 'Kopi khas Vietnam yang dipadukan dengan krim telur lembut dan manis. Menghasilkan tekstur creamy dengan perpaduan rasa kopi yang kuat dan topping yang kaya rasa.';

    default:
      return 'Nikmati sajian kopi pilihan dengan cita rasa khas dan aroma yang menggugah selera.';
  }
}

class MenuItem extends StatelessWidget {
  final CoffeeNotifier notifier;
  final CoffeeItem item;

  const MenuItem({super.key, required this.notifier, required this.item});

  // Mengambil deskripsi dari kode jika deskripsi API masih kosong
  // atau berisi teks bawaan.
  String get description {
    final apiDescription = item.description.trim();

    if (apiDescription.isNotEmpty &&
        apiDescription.toLowerCase() !=
            'deskripsi teks detail untuk description') {
      return apiDescription;
    }

    return getMenuDescription(item.name);
  }

  // Menampilkan detail menu
  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    item.imageUrl,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.brown.shade50,
                        child: const Icon(
                          Icons.coffee,
                          size: 70,
                          color: Colors.brown,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  item.category,
                  style: TextStyle(
                    color: Colors.brown.shade600,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  formatRupiah(item.price),
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.brown.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Deskripsi Menu',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Selesai'),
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
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  item.imageUrl,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 70,
                      height: 70,
                      color: Colors.brown.shade50,
                      child: const Icon(Icons.coffee, color: Colors.brown),
                    );
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          item.category,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.brown.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatRupiah(item.price),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.brown.shade700,
                          ),
                        ),
                        QtyControls(item: item, notifier: notifier),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
