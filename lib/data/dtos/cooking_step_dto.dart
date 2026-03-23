class CookingStepDto {
  final int? id;
  final String recipeId;
  final String description;
  final int? timerMinutes;

  CookingStepDto({
    this.id,
    required this.recipeId,
    required this.description,
    this.timerMinutes,
  });

  // Chuyển từ Map (SQLite) sang DTO
  factory CookingStepDto.fromMap(Map<String, dynamic> map) {
    return CookingStepDto(
      id: map['id'] as int?,
      recipeId: map['recipe_id'] as String,
      description: map['description'] as String,
      timerMinutes: map['timer_minutes'] as int?,
    );
  }

  // Chuyển từ DTO sang Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'recipe_id': recipeId,
      'description': description,
      'timer_minutes': timerMinutes,
    };
  }
}
