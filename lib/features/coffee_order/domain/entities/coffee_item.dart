class CoffeeItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final bool isAvailable;

  CoffeeItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.isAvailable,
  });

  // Deskripsi otomatis berdasarkan nama menu
  static String getDescription(String name) {
    switch (name.toLowerCase().trim()) {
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
        return 'Nikmati sajian kopi pilihan Kohi Coffee Shop dengan cita rasa yang istimewa.';
    }
  }

  factory CoffeeItem.fromMap(Map<String, dynamic> map) {
    final String menuName = map['name']?.toString() ?? '';

    final String apiDescription = map['description']?.toString().trim() ?? '';

    return CoffeeItem(
      id: map['id']?.toString() ?? '',
      name: menuName,
      description: apiDescription.isNotEmpty
          ? apiDescription
          : getDescription(menuName),
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: map['image_url']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      isAvailable: map['is_available'] as bool? ?? true,
    );
  }

  factory CoffeeItem.fromJson(Map<String, dynamic> json) {
    return CoffeeItem.fromMap(json);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'category': category,
      'is_available': isAvailable,
    };
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }
}
