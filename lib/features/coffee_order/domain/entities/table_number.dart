class TableNumber {
  final String id;
  final String tableNumber;
  final bool isAvailable;

  TableNumber({
    required this.id,
    required this.tableNumber,
    required this.isAvailable,
  });

  factory TableNumber.fromMap(Map<String, dynamic> map) {
    final Map<String, dynamic> source = map['data'] is Map<String, dynamic> ? map['data'] as Map<String, dynamic> : map;

    final rawAvailable = source['is_available'];
    bool parsedAvailable = false;
    if (rawAvailable is bool) {
      parsedAvailable = rawAvailable;
    } else if (rawAvailable is num) {
      parsedAvailable = rawAvailable != 0;
    } else if (rawAvailable is String) {
      parsedAvailable =
          rawAvailable.toLowerCase() == 'true' || rawAvailable == '1';
    }

    return TableNumber(
      id: source['id']?.toString() ?? '',
      tableNumber: source['table_number']?.toString() ?? '',
      isAvailable: parsedAvailable,
    );
  }

  factory TableNumber.fromJson(Map<String, dynamic> json) =>
      TableNumber.fromMap(json);

  Map<String, dynamic> toMap() => {
    'id': id,
    'table_number': tableNumber,
    'is_available': isAvailable,
  };

  Map<String, dynamic> toJson() => toMap();
}
