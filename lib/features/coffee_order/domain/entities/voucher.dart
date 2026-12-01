class Voucher {
  final String id;
  final String code;
  final String title;
  final String description;
  final double value;
  final bool memberOnly;
  final bool isActive;

  Voucher({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.value,
    required this.memberOnly,
    required this.isActive,
  });

  factory Voucher.fromMap(Map<String, dynamic> map) {
    return Voucher(
      id: map["id"]?.toString() ?? '',
      code: map["code"]?.toString() ?? '',
      title: map["title"]?.toString() ?? '',
      description: map["description"]?.toString() ?? '',
      value: (map["value"] is int) ? (map["value"] as int).toDouble() : (map["value"] as double? ?? 0.0),
      memberOnly: map["member_only"] ?? false,
      isActive: map["is_active"] ?? false,
    );
  }

  factory Voucher.fromJson(Map<String, dynamic> json) => Voucher.fromMap(json);

  Map<String, dynamic> toMap() => {
    'id': id,
    'code': code,
    'title': title,
    'description': description,
    'value': value,
    'member_only': memberOnly,
    'is_active': isActive,
  };

  Map<String, dynamic> toJson() => toMap();
}