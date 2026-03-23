class IngredientDto {
  final int? id;
  final String recipeId;
  final String name;
  final double quantity;
  final String unit;

  IngredientDto({
    this.id,
    required this.recipeId,
    required this.name,
    required this.quantity,
    required this.unit,
  });

  // Chuyển từ Map (SQLite) sang DTO
  factory IngredientDto.fromMap(Map<String, dynamic> map) {
    return IngredientDto(
      id: map['id'] as int?,
      recipeId: map['recipe_id'] as String,
      name: map['name'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
    );
  }

  // Chuyển từ DTO sang Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'recipe_id': recipeId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
    };
  }
}
