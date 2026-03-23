class ShoppingItemDto {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final String feastName;
  final int isChecked; // SQLite không hỗ trợ bool, dùng 0/1

  ShoppingItemDto({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.feastName,
    required this.isChecked,
  });

  // Chuyển từ Map (SQLite) sang DTO
  factory ShoppingItemDto.fromMap(Map<String, dynamic> map) {
    return ShoppingItemDto(
      id: map['id'] as String,
      name: map['name'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      feastName: map['feast_name'] as String,
      isChecked: map['is_checked'] as int,
    );
  }

  // Chuyển từ DTO sang Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'feast_name': feastName,
      'is_checked': isChecked,
    };
  }
}
